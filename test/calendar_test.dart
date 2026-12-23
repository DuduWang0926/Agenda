import 'dart:io';
import 'dart:convert';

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
        start: 2,
        end: 8,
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
  Block block(
    String start,
    String end, {
    String? task,
    String? id,
    int version = 0,
    String calendar = 'personal',
    bool all = false,
  }) => Block(
    '研讨会',
    start,
    end,
    zone: 'Asia/Shanghai',
    calendarId: calendar,
    taskId: task,
    id: id,
    version: version,
    allDay: all,
    location: '教室',
    notes: '讲义',
    color: 0xff096d62,
  );
  test('T06 子任务两段排期，删除一段保留另一段和任务树及截止', () async {
    final parent = await store.createTask(const TaskFields('论文'));
    final child = await store.createTask(
      const TaskFields('调研', due: '2026-12-31', minutes: 90),
      parentId: parent,
    );
    final a = await store.saveBlock(
      block('2026-12-23 09:00', '2026-12-23 10:30', task: child),
    );
    final b = await store.saveBlock(
      block('2026-12-24 09:00', '2026-12-24 11:00', task: child),
    );
    final initial = await read();
    expect(initial.linked(child), hasLength(2));
    expect(initial.nodes[child]!.fields.planned, '2026-12-23');
    await store.removeBlock(initial.blocks[a]!);
    await store.db.close();
    store = await open('source');
    final result = await read();
    expect(result.nodes.keys, unorderedEquals([parent, child]));
    expect(result.nodes[child]!.parentId, parent);
    expect(result.nodes[child]!.fields.due, '2026-12-31');
    expect(result.nodes[child]!.fields.planned, '2026-12-23');
    expect(result.linked(child).single.id, b);
    expect(result.onDay('2026-12-23'), isEmpty);
    expect(result.onDay('2026-12-24').single.id, b);
  });
  test('半开区间、跨午夜、全天、显示时区、重叠并排、显隐', () async {
    final a = await store.saveBlock(
      block('2026-12-23 22:40', '2026-12-24 00:00'),
    );
    final b = await store.saveBlock(
      block('2026-12-23 23:30', '2026-12-24 01:00'),
    );
    await store.saveBlock(block('2026-12-23', '2026-12-24', all: true));
    var board = await read();
    expect(board.onDay('2026-12-23'), hasLength(3));
    expect(board.onDay('2026-12-24').single.id, b);
    expect(board.onDay('2026-12-23').any((e) => e.id == a), isTrue);
    expect(board.lanes('2026-12-23').map((e) => e.column), [0, 1]);
    await store.configure(const DaySettings(zone: 'UTC'));
    board = await read();
    expect(board.onDay('2026-12-24'), isEmpty);
    await store.saveCalendar(board.calendars.first.toggle());
    expect((await read()).onDay('2026-12-23'), isEmpty);
    await expectLater(
      store.saveBlock(block('2026-12-23 09:00', '2026-12-23 09:00')),
      throwsFormatException,
    );
  });
  test('已有计划保留、同步选项、日程引用随改期、取消未来时段', () async {
    final task = await store.createTask(
      const TaskFields('阅读', planned: '2026-12-22'),
    );
    final a = await store.saveBlock(
      block('2026-12-23 09:00', '2026-12-23 10:00', task: task),
    );
    expect((await read()).nodes[task]!.fields.planned, '2026-12-22');
    await store.saveCountdown(Countdown('阅读日', eventId: a));
    await store.saveBlock(
      block(
        '2026-12-25 09:00',
        '2026-12-25 10:00',
        task: task,
        id: a,
        version: 1,
      ),
      syncPlan: true,
    );
    final d = DayView(await read(), now);
    expect(d.target(d.events().single), '2026-12-25');
    expect(d.board.nodes[task]!.fields.planned, '2026-12-25');
    await store.changeState(task, Transition.complete, cancelFuture: true);
    expect((await read()).linked(task), isEmpty);
    expect(DayView(await read(), now).target(d.events().single), isNull);
  });
  test('完整备份独立目录恢复、逐表比对、损坏拒绝、写入中断整体回滚', () async {
    final list = await store.createList('学校');
    final root = await store.createTask(const TaskFields('学习'), listId: list);
    final task = await store.createTask(
      const TaskFields('阅读', due: '2026-12-25', notes: '资料'),
      parentId: root,
      listId: list,
    );
    final cal = await store.saveCalendar(
      const PlannerCalendar('学业', 0xff3156be),
    );
    final a = await store.saveBlock(
      block('2026-12-23 09:00', '2026-12-23 10:00', task: task, calendar: cal),
    );
    await store.saveCountdown(Countdown('阅读日', eventId: a));
    await store.changeState(task, Transition.complete);
    final file = File('${dir.path}/copy.agenda');
    await file.writeAsString(await store.backup());
    final data = await file.readAsString();
    final dest = await open('target');
    try {
      final before = await dest.backup();
      final metadata = await dest.db.select(dest.db.localMetadata).getSingle();
      final preview = await dest.preview(data);
      expect(preview['tasks'], 2);
      expect(await dest.backup(), before);
      await expectLater(
        dest.restore(data.replaceFirst('资料', '损坏')),
        throwsA(anything),
      );
      expect(await dest.backup(), before);
      await dest.db.customStatement(
        "CREATE TEMP TRIGGER fail BEFORE INSERT ON milestones BEGIN SELECT RAISE(FAIL,'interrupted');END",
      );
      await expectLater(
        dest.restore(data),
        throwsA(predicate((e) => e.toString().contains('interrupted'))),
      );
      expect(await dest.backup(), before);
      await dest.db.customStatement('DROP TRIGGER fail');
      await dest.restore(data);
      expect(await dest.db.select(dest.db.localMetadata).getSingle(), metadata);
      expect(jsonDecode(await dest.backup()), jsonDecode(data));
      expect((await dest.watchBoard().first).linked(task).single.id, a);
      await expectLater(dest.restore(data.substring(0, 10)), throwsA(anything));
      expect(await dest.backup(), data);
    } finally {
      await dest.db.close();
    }
    final restart = await open('target');
    try {
      expect(await restart.backup(), data);
      await restart.createTask(const TaskFields('重开后添加'));
    } finally {
      await restart.db.close();
    }
  });

  test('v3 迁移保留计划、倒数日来源、设置及历史', () async {
    final id = await store.createTask(
      const TaskFields('考试', due: '2026-12-25', planned: '2026-12-23'),
    );
    await store.saveCountdown(Countdown('考试倒数', taskId: id));
    final db = store.db;
    final logs = await db.select(db.changes).get();
    for (final sql in [
      'ALTER TABLE milestones DROP COLUMN event_id',
      'ALTER TABLE preferences DROP COLUMN scale',
      'ALTER TABLE preferences DROP COLUMN show_due',
      'DROP TABLE appointments',
      'DROP TABLE planners',
      'DROP TABLE task_edges',
      'DROP TABLE work_logs',
      'DROP TABLE routines',
      'DROP TABLE alarm_marks',
      'DROP TABLE cycles',
      'PRAGMA user_version=3',
    ]) {
      await db.customStatement(sql);
    }
    await db.close();
    store = await open('source');
    final board = await read();
    expect(board.nodes[id]!.fields.planned, '2026-12-23');
    expect(board.settings.scale, 100);
    expect(board.settings.showDue, isTrue);
    expect(board.settings.start, 2);
    expect(board.countdowns.single.taskId, id);
    expect(await store.db.select(store.db.changes).get(), logs);
    await store.saveBlock(
      block('2026-12-23 17:00', '2026-12-23 18:00', task: id),
    );
    expect((await read()).linked(id), hasLength(1));
  });
  test('排期失败同时回滚任务计划、日历和日志，归档只取消未来段', () async {
    final id = await store.createTask(const TaskFields('选修'));
    final before = await store.backup();
    await store.db.customStatement(
      "CREATE TEMP TRIGGER inject AFTER INSERT ON appointments BEGIN SELECT RAISE(FAIL,'test');END",
    );
    await expectLater(
      store.saveBlock(block('2026-12-23 12:00', '2026-12-23 13:00', task: id)),
      throwsA(anything),
    );
    expect(await store.backup(), before);
    await store.db.customStatement('DROP TRIGGER inject');
    final past = await store.saveBlock(
      block('2026-12-21 12:00', '2026-12-21 13:00', task: id),
    );
    await store.saveBlock(
      block('2026-12-23 12:00', '2026-12-23 13:00', task: id),
    );
    await store.changeState(id, Transition.archive, cancelFuture: true);
    expect((await read()).linked(id).single.id, past);
  });
}
