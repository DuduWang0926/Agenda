import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'dart:io';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

class _TargetDatabase extends AgendaDatabase {
  _TargetDatabase(super.executor);
}

void main() {
  setUpAll(tz.initializeTimeZones);
  late Directory dir;
  late LocalInbox store;
  var seq = 0;
  var now = DateTime.utc(2026, 12, 22, 1);
  Future<LocalInbox> open(String name) async {
    final folder = await Directory('${dir.path}/$name').create();
    final executor = NativeDatabase(File('${folder.path}/agenda.sqlite'));
    final s = LocalInbox(
      name == 'source' ? AgendaDatabase(executor) : _TargetDatabase(executor),
      now: () => now,
      newId: () => 'id-${seq++}',
    );
    await s.initialize();
    return s;
  }

  setUp(() async {
    now = DateTime.utc(2026, 12, 22, 1);
    dir = await Directory.systemTemp.createTemp('agenda-calendar-');
    store = await open('source');
    await store.configure(
      const DaySettings(
        zone: 'Asia/Shanghai',
        start: 5,
        end: 5,
        weekStart: 7,
        scale: 110,
      ),
    );
  });
  tearDown(() async {
    await store.db.close();
    await dir.delete(recursive: true);
  });
  Future<Board> read() => store.watchBoard().first;

  test('前置防环、完成解除、撤销等待、重开和移除', () async {
    final a = await store.createTask(const TaskFields('A'));
    final b = await store.createTask(const TaskFields('B'));
    final c = await store.createTask(const TaskFields('C'));
    await store.require(b, a, true);
    await store.require(c, b, true);
    final prior = await store.backup();
    for (final pre in [a, b, c]) {
      await expectLater(store.require(a, pre, true), throwsStateError);
    }
    expect(await store.backup(), prior);
    expect((await read()).waiting(b), [a]);
    await store.changeState(a, Transition.complete);
    expect((await read()).waiting(b), isEmpty);
    await store.changeState(a, Transition.undo);
    await store.db.close();
    store = await open('source');
    expect((await read()).waiting(b), [a]);
    await store.require(b, a, false);
    expect((await read()).waiting(b), isEmpty);
  });
  test('P06 4 小时任务安排两小时加 3 小时，超出 30 分钟不移动日期', () async {
    final a = await store.createTask(
      const TaskFields('报告', planned: '2026-12-21', minutes: 240),
    );
    final b = await store.createTask(
      const TaskFields('阅读', planned: '2026-12-22', minutes: 210),
    );
    await store.logMinutes(b, 30, now);
    await store.saveBlock(
      Block(
        '上午',
        '2026-12-22 10:00',
        '2026-12-22 12:00',
        zone: 'Asia/Shanghai',
        taskId: a,
      ),
    );
    await store.saveBlock(
      Block(
        '明天',
        '2026-12-23 10:00',
        '2026-12-23 12:00',
        zone: 'Asia/Shanghai',
        taskId: a,
      ),
    );
    await store.setRoutine(const Routine(capacity: 270));
    final board = await read();
    final load = DayView(board, now).load;
    expect(load.minutes, 300);
    expect(load.over, 30);
    expect(board.nodes[a]!.fields.planned, '2026-12-21');
    expect(board.nodes[b]!.fields.planned, '2026-12-22');
  });

  test('本地提醒提前、稍后、撤销、改期、归档、删除与重开去重', () async {
    await store.setRoutine(
      const Routine(enabled: true, advance: 10, clock: '09:10'),
    );
    final id = await store.createTask(
      const TaskFields(
        '作业',
        planned: '2026-12-22',
        due: '2026-12-22',
        dueTime: '09:30',
        zone: 'Asia/Shanghai',
      ),
    );
    await store.saveCountdown(const Countdown('考试', target: '2026-12-22'));
    final event = await store.saveBlock(
      const Block(
        '课程',
        '2026-12-22 09:10',
        '2026-12-22 10:00',
        zone: 'Asia/Shanghai',
      ),
    );
    final first = await store.claimAlerts();
    expect(
      first.map((e) => e.id.split(':').first),
      unorderedEquals(['plan', 'event', 'countdown']),
    );
    for (final item in first) {
      await store.snooze(item, 5);
    }
    await store.db.close();
    store = await open('source');
    expect(await store.claimAlerts(), isEmpty);
    final b = await read();
    await store.edit(
      b.nodes[id]!,
      const TaskFields(
        '作业',
        planned: '2026-12-23',
        due: '2026-12-22',
        dueTime: '09:50',
        zone: 'Asia/Shanghai',
      ),
    );
    await store.removeBlock(b.blocks[event]!);
    now = now.add(const Duration(minutes: 5));
    expect((await store.claimAlerts()).single.title, contains('考试'));
    now = now.add(const Duration(minutes: 15));
    expect(await store.claimAlerts(), isEmpty);
    await store.changeState(id, Transition.complete);
    expect(DayView(await read(), now).alerts, isEmpty);
    await store.changeState(id, Transition.undo);
    expect(DayView(await read(), now).alerts.length, 2);
    await store.changeState(id, Transition.archive);
    now = now.add(const Duration(minutes: 20));
    expect(await store.claimAlerts(), isEmpty);
  });
  test('父子去重、缺估、跨日、历史回放与备份', () async {
    final a = await store.createTask(
      const TaskFields('项目', planned: '2026-12-22', minutes: 300),
    );
    final b = await store.createTask(
      const TaskFields('小节', planned: '2026-12-22', minutes: 60),
      parentId: a,
    );
    final c = await store.createTask(
      const TaskFields('缺估', planned: '2026-12-22'),
    );
    await store.require(c, b, true);
    await store.logMinutes(b, 70, now);
    await store.saveBlock(
      Block(
        '夜间',
        '2026-12-21 23:40',
        '2026-12-22 00:30',
        taskId: b,
        zone: 'Asia/Shanghai',
      ),
    );
    final load = DayView(await read(), now).load;
    expect(load.minutes, 30);
    expect(load.missing, {c});
    await store.changeState(b, Transition.complete);
    await store.changeState(c, Transition.archive);
    now = now.add(const Duration(days: 1));
    await store.changeState(b, Transition.undo);
    await store.changeState(c, Transition.unarchive);
    final r = await store.review('2026-12-22', 1);
    expect(r.completed, {b});
    expect(r.archived, {c});
    expect(r.estimated, 60);
    expect(r.scheduled, 30);
    expect(r.actual, 70);
    expect(r.deviation, 10);
    final target = await open('backup');
    try {
      await target.restore(await store.backup());
      expect(await target.backup(), await store.backup());
      final board = await target.watchBoard().first;
      expect(board.waiting(c), [b]);
      expect(board.actual(b), 70);
    } finally {
      await target.db.close();
    }
  });

  test('v5 设置与系列升级、恢复、写入回滚', () async {
    final id = await store.createTask(
      const TaskFields('练习', planned: '2026-12-22'),
    );
    await store.repeat(id, Rule('2026-12-22', count: 2));
    final old = jsonDecode(jsonDecode(await store.backup())['data']);
    old['schema'] = 5;
    for (final table in [
      'alarm_marks',
      'work_logs',
      'task_edges',
      'routines',
    ]) {
      old['tables'].remove(table);
      await store.db.customStatement('DROP TABLE $table');
    }
    await store.db.customStatement('PRAGMA user_version=5');
    await store.db.close();
    store = await open('source');
    expect((await read()).series.single.members.length, 2);
    final data = jsonEncode(old);
    await store.restore(
      jsonEncode({
        'data': data,
        'sha256': sha256.convert(utf8.encode(data)).toString(),
      }),
    );
    final before = await store.backup();
    await store.db.customStatement(
      "CREATE TRIGGER fail BEFORE INSERT ON changes BEGIN SELECT RAISE(FAIL,'abort'); END",
    );
    await expectLater(store.logMinutes(id, 50, now), throwsA(anything));
    await expectLater(
      store.setRoutine(const Routine(capacity: 360)),
      throwsA(anything),
    );
    expect(await store.backup(), before);
  });
  test('重复单期停课、跳过、关闭通知与工时撤销，停滞项目恢复', () async {
    final project = await store.createList('课程');
    final a = await store.createTask(
      const TaskFields('复习', planned: '2026-12-22'),
      listId: project,
    );
    await store.repeat(a, Rule('2026-12-22', count: 2));
    await store.setRoutine(const Routine(enabled: true));
    final s = (await read()).series.single;
    await store.control(s.id, '跳过本次', member: a);
    final e = await store.saveBlock(
      const Block(
        '实验',
        '2026-12-22 09:00',
        '2026-12-22 10:00',
        zone: 'Asia/Shanghai',
      ),
    );
    await store.repeat(e, Rule('2026-12-22', count: 2));
    await store.removeBlock((await read()).blocks[e]!);
    expect(await store.claimAlerts(), isEmpty);
    await store.setRoutine(const Routine());
    now = now.add(const Duration(days: 1));
    expect(await store.claimAlerts(), isEmpty);
    now = now.add(const Duration(days: 15));
    expect((await read()).stalled(now), contains(project));
    final b = s.members['2026-12-23']!;
    await store.logMinutes(b, 40, now);
    expect((await read()).stalled(now), isEmpty);
    await store.removeEffort((await read()).efforts.single.id);
    expect((await read()).actual(b), 0);
  });

  test('同分钟完成并撤销不重响，关闭后重新启用不恢复稍后提醒', () async {
    await store.setRoutine(const Routine(enabled: true));
    final id = await store.createTask(
      const TaskFields('验收', planned: '2026-12-22', due: '2026-12-22'),
    );
    final alerts = await store.claimAlerts();
    expect(alerts.length, 2);
    await store.snooze(alerts.first, 5);
    await store.changeState(id, Transition.complete);
    await store.changeState(id, Transition.undo);
    expect(await store.claimAlerts(), isEmpty);
    await store.setRoutine(const Routine());
    await store.setRoutine(const Routine(enabled: true));
    now = now.add(const Duration(minutes: 5));
    expect(await store.claimAlerts(), isEmpty);
    expect(
      (await read()).marks.values.every((m) => m.snoozeUs == null),
      isTrue,
    );
  });
}
