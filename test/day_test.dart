import 'dart:io';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() {
  setUpAll(tz.initializeTimeZones);
  late Directory dir;
  late LocalInbox store;
  late DateTime now;
  late String id;
  var seq = 0;
  void at(int day, [int hour = 0, int minute = 0]) {
    now = DateTime.utc(2026, 12, day, hour - 8, minute);
  }

  Future<void> open() async {
    store = LocalInbox(
      AgendaDatabase(NativeDatabase(File('${dir.path}/day.db'))),
      now: () => now,
      newId: () => 'id-${seq++}',
    );
    await store.initialize();
  }

  Future<void> reopen() async {
    await store.db.close();
    await open();
  }

  Future<DayView> view({int offset = 0}) async =>
      DayView(await store.watchBoard().first, now, offset: offset);
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('agenda-day-');
    at(22);
    await open();
    await store.configure(const DaySettings(zone: 'Asia/Shanghai'));
  });
  tearDown(() async {
    await store.db.close();
    await dir.delete(recursive: true);
  });
  const fields = TaskFields(
    '考试',
    planned: '2026-12-28',
    due: '2026-12-31',
    notes: '资料',
    important: true,
  );
  Future<void> seed() async {
    id = await store.createTask(fields);
  }

  Future<void> start() async {
    at(22);
    final d = await view();
    expect(d.board.rows().single.node.id, id);
    expect(d.visibleCount, 0);
    expect(d.board.nodes[id]!.fields.important, isTrue);
    expect(d.ids(Filter.week), isEmpty);
    expect((await view(offset: 1)).ids(Filter.week), {id});
    expect(d.ids(Filter.month), {id});
    expect((await view(offset: 1)).ids(Filter.month), isEmpty);
    at(23);
    expect((await view()).ids(Filter.start), {id});
    at(26);
    final both = await view();
    expect(both.ids(Filter.start), {id});
    expect(both.ids(Filter.end), {id});
    expect(both.visibleCount, 1);
    at(28);
    final today = await view();
    expect(today.ids(Filter.today), {id});
    expect(today.ids(Filter.start), isEmpty);
    expect(today.board.nodes.length, 1);
  }

  Future<void> carry() async {
    at(28);
    await store.db.close();
    at(30);
    await open();
    final d = await view();
    expect(d.ids(Filter.today), {id});
    final n = d.board.nodes[id]!;
    expect(n.fields.planned, '2026-12-28');
    await store.edit(n, n.fields.withPlan(null));
    for (final day in [30, 31]) {
      at(day);
      final x = await view();
      expect(x.ids(Filter.today), isEmpty);
      expect(x.ids(Filter.unplanned), {id});
      expect(x.board.nodes[id]!.fields.notes, '资料');
      expect(x.ids(day == 31 ? Filter.due : Filter.end), {id});
    }
  }

  Future<void> archive() async {
    at(31);
    await store.changeState(id, Transition.archive);
    at(32);
    await reopen();
    final d = await view();
    expect(d.ids(Filter.overdue), isEmpty);
    expect(d.visibleCount, 0);
    expect(d.completed, 0);
    expect(d.board.rows(stage: Stage.archived).single.node.id, id);
    await store.changeState(id, Transition.unarchive);
    expect((await view()).ids(Filter.overdue), {id});
  }

  test('T01 窗口包含第 5 日、周月与首页去重', () async {
    await seed();
    await start();
  });
  test('T02 离线重开、移回保留截止', () async {
    await seed();
    await carry();
  });
  test('T03 未完成存档跨年恢复', () async {
    id = await store.createTask(fields.withPlan(null));
    await archive();
  });
  test('T01–T03 连续场景', () async {
    await seed();
    await start();
    await carry();
    await archive();
  });
  test('T04 严格晚于时刻，纯日期次日逾期', () async {
    final a = await store.createTask(
      const TaskFields(
        '时刻',
        due: '2026-12-31',
        dueTime: '18:00',
        zone: 'Asia/Shanghai',
      ),
    );
    final b = await store.createTask(const TaskFields('全天', due: '2026-12-31'));
    at(31, 18);
    expect((await view()).ids(Filter.due), {a, b});
    at(31, 18, 1);
    final d = await view();
    expect(d.ids(Filter.overdue), {a});
    expect(d.ids(Filter.due), {b});
    expect(d.ids(Filter.today), isEmpty);
    at(32);
    expect((await view()).ids(Filter.overdue), {a, b});
    expect((await view()).ids(Filter.today), isEmpty);
  });
  test('独立窗口、周日开周、完成与撤销、删除', () async {
    await seed();
    at(27);
    await store.configure(
      const DaySettings(zone: 'Asia/Shanghai', start: 0, weekStart: 7),
    );
    await reopen();
    final d = await view();
    expect(d.ids(Filter.week), {id});
    expect(d.ids(Filter.start), isEmpty);
    expect(d.ids(Filter.end), {id});
    await store.configure(const DaySettings(zone: 'Asia/Shanghai', end: 0));
    expect((await view()).ids(Filter.start), {id});
    expect((await view()).ids(Filter.end), isEmpty);
    await store.changeState(id, Transition.complete);
    expect((await view()).completed, 1);
    expect((await view()).visibleCount, 0);
    at(28);
    expect((await view()).completed, 0);
    await store.changeState(id, Transition.undo);
    at(27);
    expect((await view()).completed, 0);
    await store.changeState(id, Transition.delete);
    expect((await view()).visibleCount, 0);
  });
  test('时区仅转换带时刻截止，结转保留周月归属', () async {
    final a = await store.createTask(
      const TaskFields(
        '跨年',
        planned: '2026-12-20',
        due: '2026-12-31',
        dueTime: '20:00',
        zone: 'UTC',
      ),
    );
    at(32);
    final d = await view();
    expect(d.ids(Filter.due), {a});
    expect(d.ids(Filter.today), {a});
    expect(d.ids(Filter.month), isEmpty);
    expect(d.ids(Filter.week), isEmpty);
    await store.configure(const DaySettings(zone: 'UTC'));
    expect((await view()).today, '2026-12-31');
    expect((await view()).ids(Filter.month), {a});
  });

  test('倒数日跨半年置顶、日期引用、周年、归档与恢复', () async {
    await seed();
    await store.saveCountdown(
      const Countdown(
        '半年后考试',
        target: '2027-06-22',
        pinned: true,
        color: 123,
        notes: '带证件',
      ),
    );
    await store.saveCountdown(Countdown('交卷', taskId: id));
    await store.saveCountdown(
      const Countdown('纪念日', target: '2024-02-29', annual: true),
    );
    await reopen();
    var d = await view();
    expect(d.events().map((e) => e.name), ['半年后考试', '交卷', '纪念日']);
    final exam = d.events().first, reference = d.events()[1];
    expect(exam.notes, '带证件');
    expect(exam.color, 123);
    expect(d.target(reference), '2026-12-31');
    expect(d.target(d.events().last), '2027-02-28');
    await store.edit(
      d.board.nodes[id]!,
      const TaskFields('考试', due: '2026-12-22'),
    );
    d = await view();
    expect(d.distance(d.target(reference)!), 0);
    at(24);
    d = await view();
    expect(d.distance(d.target(reference)!), -2);
    await store.changeState(id, Transition.delete);
    expect((await view()).target(reference), isNull);
    await store.changeState(id, Transition.restore);
    expect((await view()).target(reference), '2026-12-22');
    await store.saveCountdown(exam.archive(true));
    await reopen();
    d = await view();
    expect(d.events(), hasLength(2));
    await store.saveCountdown(d.events(archived: true).single.archive(false));
    expect((await view()).events().first.name, exam.name);
  });
  test('v2 升级保留任务、变更、设备，设置和倒数日写日志失败回滚', () async {
    await seed();
    final db = store.db;
    final old = await db.select(db.tasks).getSingle();
    final device = await db.select(db.localMetadata).getSingle();
    await db.customStatement('DROP TABLE milestones');
    await db.customStatement('DROP TABLE preferences');
    await db.customStatement('DROP TABLE appointments');
    await db.customStatement('DROP TABLE planners');
    await db.customStatement(
      "DELETE FROM changes WHERE entity_type='settings'",
    );
    final logs = await db.select(db.changes).get();
    await db.customStatement('DROP TABLE task_edges');
    await db.customStatement('DROP TABLE work_logs');
    await db.customStatement('DROP TABLE routines');
    await db.customStatement('DROP TABLE alarm_marks');
    await db.customStatement('DROP TABLE cycles');
    await db.customStatement('PRAGMA user_version=2');
    await reopen();
    final next = store.db;
    expect(await next.select(next.tasks).getSingle(), old);
    expect(await next.select(next.localMetadata).getSingle(), device);
    expect(await next.select(next.changes).get(), logs);
    await next.customStatement(
      "CREATE TEMP TRIGGER fail AFTER INSERT ON changes BEGIN SELECT RAISE(FAIL,'test');END",
    );
    await expectLater(
      store.configure(const DaySettings(start: 3)),
      throwsA(anything),
    );
    await expectLater(
      store.saveCountdown(const Countdown('考试', target: '2026-12-22')),
      throwsA(anything),
    );
    expect((await view()).settings.start, 5);
    expect((await view()).events(), isEmpty);
    expect(await next.select(next.changes).get(), logs);
  });
}
