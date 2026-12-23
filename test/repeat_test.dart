import 'dart:io';

import 'package:agenda/domain/inbox.dart';

import 'package:crypto/crypto.dart';

import 'dart:convert';

import 'package:agenda/domain/ics.dart';
import 'package:agenda/platform/feeds.dart';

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
  final now = DateTime.utc(2026, 12, 22, 1);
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

  test('T05 每日独立，重开两次，改期、存档与备份恢复', () async {
    final id = await store.createTask(
      const TaskFields(
        '背词',
        planned: '2026-12-21',
        due: '2026-12-22',
        dueTime: '20:00',
        zone: 'Asia/Shanghai',
      ),
    );
    await store.repeat(id, Rule('2026-12-21', count: 4));
    final today = (await read()).nodes.values.singleWhere(
      (n) => n.fields.planned == '2026-12-22',
    );
    await store.changeState(today.id, Transition.complete);
    for (var i = 0; i < 2; i++) {
      await store.db.close();
      store = await open('source');
      final b = await read();
      expect(b.nodes.length, 4);
      expect(b.nodes[id]!.stage, Stage.active);
      expect(b.nodes[today.id]!.stage, Stage.done);
      expect(
        b.nodes.values
            .singleWhere((n) => n.fields.planned == '2026-12-23')
            .fields
            .due,
        '2026-12-24',
      );
    }
    final first = (await read()).nodes[id]!;
    await store.edit(first, first.fields.withPlan('2026-12-20'));
    await store.changeState(id, Transition.archive);
    final target = await open('target');
    try {
      await target.restore(await store.backup());
      final b = await target.watchBoard().first;
      expect(b.nodes[id]!.stage, Stage.archived);
      expect(b.nodes[id]!.fields.planned, '2026-12-20');
      expect(b.nodes[today.id]!.stage, Stage.done);
      expect(b.nodes.values.where((n) => n.stage == Stage.active).length, 2);
    } finally {
      await target.db.close();
    }
  });

  test('单双周、停课、调课、两轮导入、只读订阅断网及恢复', () async {
    for (final odd in [true, false]) {
      final start = odd ? '2026-12-21' : '2026-12-28';
      final id = await store.saveBlock(
        Block(
          odd ? '物理,实验' : '数学',
          '$start 09:00',
          '$start 10:30',
          zone: 'Asia/Shanghai',
          notes: '教室;一\n二',
        ),
      );
      await store.repeat(
        id,
        Rule(
          start,
          freq: 'WEEKLY',
          semester: '2026-12-21',
          parity: odd ? 1 : 2,
          count: 4,
        ),
      );
    }
    final b = await read();
    expect(b.blocks.length, 8);
    Block at(String d) =>
        b.blocks.values.singleWhere((e) => e.start == '$d 09:00');
    await store.removeBlock(at('2027-01-04'));
    final move = at('2027-01-11');
    await store.saveBlock(
      move.at(
        '2027-01-12 13:00',
        '2027-01-12 14:30',
        key: move.id,
        revision: move.version,
      ),
    );
    final ics = exportIcs(await read(), 'personal');
    final preview = IcsPreview(ics);
    expect(preview.errors, isEmpty);
    expect(preview.items.length, 2);
    final target = await open('target');
    Future<Board> loaded() => target.watchBoard().first;
    List<String> rows(Board b) =>
        b.blocks.values.map((e) => jsonEncode(e.encode())).toList()..sort();
    try {
      for (final update in [false, false, true]) {
        await target.importSeries(
          preview.items,
          '课程',
          'personal',
          update: update,
        );
        final restored = await loaded();
        expect(restored.blocks.length, 7);
        expect(rows(restored), rows(await read()));
        expect(
          restored.series.expand((s) => s.exceptions.keys),
          unorderedEquals(['2027-01-04', '2027-01-11']),
        );
      }
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) {
        r.response.write(ics);
        r.response.close();
      });
      final feedId = await target.subscribe(
        'http://127.0.0.1:${server.port}/test.ics',
        'personal',
      );
      Future<Series> feed() async =>
          (await loaded()).series.singleWhere((s) => s.id == feedId);
      try {
        await refreshFeed(target, await feed(), 'UTC');
      } finally {
        await server.close(force: true);
      }
      final cached = await target.backup();
      expect((await feed()).success, isNotNull);
      await expectLater(
        refreshFeed(target, await feed(), 'UTC'),
        throwsA(isA<SocketException>()),
      );
      expect(await target.backup(), cached);
      final result = await loaded();
      expect(result.blocks.length, 14);
      await expectLater(
        target.removeBlock(
          result.blocks.values.firstWhere((e) => result.membership[e.id]!.feed),
        ),
        throwsStateError,
      );
      await store.restore(cached);
      expect(rows(await read()), rows(result));
    } finally {
      await target.db.close();
    }
  });
  test('日历间隔、闰年、结束边界和失败报告', () {
    expect(Rule('2024-02-29', freq: 'YEARLY').dates('2028-02-29'), [
      '2024-02-29',
      '2028-02-29',
    ]);
    expect(
      Rule(
        '2026-01-31',
        freq: 'MONTHLY',
        until: '2026-03-31',
      ).dates('2027-01-01'),
      ['2026-01-31', '2026-03-31'],
    );
    expect(
      Rule(
        '2026-12-21',
        freq: 'WEEKLY',
        interval: 2,
        weekdays: [1, 3],
      ).dates('2027-01-06'),
      ['2026-12-21', '2026-12-23', '2027-01-04', '2027-01-06'],
    );
    final p = IcsPreview(
      'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:a\nSUMMARY:节日\nDTSTART;VALUE=DATE:20261221\nEND:VEVENT\nBEGIN:VEVENT\nUID:b\nEND:VEVENT\nEND:VCALENDAR',
    );
    expect(p.errors.length, 1);
    expect(p.items.single.event('2026-12-21').end, '2026-12-22');
  });
  test('v4 升级和旧备份恢复', () async {
    await store.add(TaskTitle('原任务'));
    final body = jsonDecode(jsonDecode(await store.backup())['data']);
    body['schema'] = 4;
    for (final name in [
      'cycles',
      'task_edges',
      'work_logs',
      'routines',
      'alarm_marks',
    ]) {
      body['tables'].remove(name);
    }
    final data = jsonEncode(body);
    await store.db.customStatement('DROP TABLE task_edges');
    await store.db.customStatement('DROP TABLE work_logs');
    await store.db.customStatement('DROP TABLE routines');
    await store.db.customStatement('DROP TABLE alarm_marks');
    await store.db.customStatement('DROP TABLE cycles');
    await store.db.customStatement('PRAGMA user_version=4');
    await store.db.close();
    store = await open('source');
    expect((await read()).nodes.values.single.fields.title, '原任务');
    await store.restore(
      jsonEncode({
        'data': data,
        'sha256': sha256.convert(utf8.encode(data)).toString(),
      }),
    );
    expect((await read()).nodes.length, 1);
  });

  test('本次及以后、跳过、暂停和变更周期后保留处理状态', () async {
    final id = await store.createTask(
      const TaskFields('练习', planned: '2026-12-21'),
    );
    await store.repeat(id, Rule('2026-12-21', count: 6));
    var b = await read();
    final s = b.series.single;
    final today = s.members['2026-12-22']!, next = s.members['2026-12-23']!;
    await store.changeState(today, Transition.complete);
    await store.control(s.id, '跳过本次', member: next);
    await store.control(s.id, '暂停');
    b = await read();
    expect(b.nodes.values.where(b.isActive).length, 1);
    await store.control(s.id, '恢复');
    b = await read();
    expect(b.nodes.values.where(b.isActive).length, 4);
    final fourth = b.nodes[s.members['2026-12-24']]!;
    await store.edit(
      fourth,
      const TaskFields('听写', planned: '2026-12-25'),
      scope: Scope.following,
    );
    b = await read();
    expect(b.nodes[id]!.fields.title, '练习');
    expect(b.nodes[s.members['2026-12-25']]!.fields.planned, '2026-12-26');
    await store.reviseRule(s.id, Rule('2026-12-21', interval: 2, count: 4));
    b = await read();
    expect(b.nodes[today]!.stage, Stage.done);
    expect(b.isActive(b.nodes[next]!), isFalse);
    expect(b.nodes.values.where(b.isActive).length, 3);
    expect(b.nodes[b.series.single.members['2026-12-27']]!.fields.title, '听写');
    await store.control(s.id, '结束');
    b = await read();
    expect(b.nodes.values.where(b.isActive).length, 1);
  });
  test('远期展开幂等，日程范围修改、停课与事务回滚', () async {
    final id = await store.saveBlock(
      const Block('实验', '2026-12-21', '2026-12-22', zone: 'UTC', allDay: true),
    );
    await store.repeat(id, Rule('2026-12-21', freq: 'MONTHLY'));
    await store.expand('2027-06-30');
    final saved = await store.backup();
    await store.expand('2027-06-30');
    expect(await store.backup(), saved);
    final b = await read();
    expect(b.blocks.length, 7);
    final second = b.blocks.values.singleWhere((e) => e.start == '2027-01-21');
    await store.removeBlock(second);
    final first = b.blocks[id]!;
    await store.saveBlock(
      Block(
        '新实验',
        first.start,
        first.end,
        id: id,
        version: first.version,
        zone: 'UTC',
        allDay: true,
      ),
      scope: Scope.all,
    );
    expect(
      (await read()).blocks.values.where((e) => e.title == '新实验').length,
      6,
    );
    final before = await store.backup();
    await store.db.customStatement(
      "CREATE TRIGGER fail BEFORE UPDATE ON cycles BEGIN SELECT RAISE(FAIL,'abort'); END",
    );
    await expectLater(store.expand('2027-08-31'), throwsA(anything));
    expect(await store.backup(), before);
  });
}
