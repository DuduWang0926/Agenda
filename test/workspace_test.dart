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
  late AgendaDatabase db;
  late LocalInbox store;
  var seq = 0;
  Future<void> open({bool migrate = false}) async {
    db = AgendaDatabase(
      NativeDatabase(
        File('${dir.path}/test.sqlite'),
        setup: (raw) {
          if (migrate) {
            raw.execute(File('test/schema_v1.sql').readAsStringSync());
            raw.execute("""
        INSERT INTO local_metadata VALUES(1,'old-device');
        INSERT INTO task_lists VALUES('in',1,1,1,'old-device',0,'inbox','收件箱');
        INSERT INTO tasks VALUES('old',1,1,1,'old-device',0,'in','已有中文任务');
        INSERT INTO tasks VALUES('new',2,2,1,'old-device',0,'in','新任务');
        INSERT INTO changes VALUES('c1','task','old','old-device',1,NULL,1,NULL,'{"title":"已有中文任务"}');
        """);
          }
        },
      ),
    );
    store = LocalInbox(
      db,
      now: () => DateTime.utc(2026, 12, 23, 10, 0, seq++),
      newId: () => 'key-${seq++}',
    );
    await store.initialize();
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('agenda-v2-');
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });
  Future<Board> read() => store.watchBoard().first;
  Future<String> add(String title, [String? parent]) =>
      store.createTask(TaskFields(title), parentId: parent);

  test('v1 升级保留设备、已有内容、顺序、变更基线，v2 可编辑和重开', () async {
    await open(migrate: true);
    final board = await read();
    expect(board.inbox.id, 'in');
    expect(board.rows().map((r) => r.node.id), ['new', 'old']);
    expect(board.nodes['old']!.fields.title, '已有中文任务');
    expect(
      (await db.select(db.localMetadata).getSingle()).deviceId,
      'old-device',
    );
    final before = await db.select(db.changes).getSingle();
    expect(before.id, 'c1');
    await store.edit(
      board.nodes['old']!,
      const TaskFields('修改后的标题', notes: '旧库'),
    );
    final logs = await store.history('old');
    expect(logs.first.before, {'title': '已有中文任务', 'notes': ''});
    expect(logs.first.after, {'title': '修改后的标题', 'notes': '旧库'});
    await db.close();
    await open();
    expect((await read()).nodes['old']!.version, 2);
    expect((await db.select(db.changes).get()).first, before);
    expect((await db.select(db.changes).get()).last.baseVersion, 1);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('P02 四层树跨父项跨列表移动、防环、三个有效叶子 1/2 → 1/3，重启比对全库', () async {
    await open();
    final a = await add('科研');
    final b = await add('调研', a);
    final c = await add('资料', b);
    const details = TaskFields(
      '阅读',
      planned: '2026-12-25',
      due: '2026-12-24',
      dueTime: '18:30',
      zone: 'Asia/Shanghai',
      notes: '**研究方法**',
      tags: '论文,实验',
      links: 'https://example.com',
      minutes: 45,
      priority: 3,
      important: true,
    );
    final d = await store.createTask(details, parentId: c);
    final e = await add('实验', c);
    final f = await add('报告', b);
    final list = await store.createList('学业');
    final target = await store.createTask(const TaskFields('课程'), listId: list);
    final original = (await db.select(db.tasks).get()).singleWhere(
      (row) => row.id == d,
    );
    await store.move(b, list, target);
    final board = await read();
    expect(board.path(d), '学业 / 课程 / 调研 / 资料 / 阅读');
    expect(board.subtree(b).map((n) => n.id), containsAll([b, c, d, e, f]));
    expect(board.subtree(b).every((n) => n.listId == list), isTrue);
    final moved = (await db.select(db.tasks).get()).singleWhere(
      (row) => row.id == d,
    );
    expect(
      moved,
      original.copyWith(listId: list, version: 2, updatedUs: moved.updatedUs),
    );
    expect((await store.history(d)).first.before, {'listId': board.inbox.id});
    final logs = await db.select(db.changes).get();
    await expectLater(store.move(b, list, d), throwsStateError);
    await expectLater(store.move(c, list, c), throwsStateError);
    expect(await db.select(db.changes).get(), logs);
    await store.changeState(d, Transition.complete);
    await store.changeState(f, Transition.archive);
    expect((await read()).progress(target), (1, 2));
    await db.close();
    await open();
    expect((await read()).progress(b), (1, 2));
    await store.changeState(f, Transition.unarchive, newPlan: '2026-12-29');
    expect((await read()).progress(b), (1, 3));
    final saved = await db.select(db.tasks).get();
    final changes = await db.select(db.changes).get();
    await db.close();
    await open();
    expect(await db.select(db.tasks).get(), saved);
    expect(await db.select(db.changes).get(), changes);
    final reopened = await read();
    expect(reopened.progress(target), (1, 3));
    expect(reopened.nodes[f]!.fields.planned, '2026-12-29');
    expect(reopened.path(d), board.path(d));
    expect(reopened.nodes[d]!.stage, Stage.done);
  });

  test('列表与同级排序、搜索、日期与优先级、历史项目恢复', () async {
    await open();
    final a = await store.createList('临时');
    final b = await store.createList('项目');
    await store.renameList(a, '实习');
    await store.manageList(a, ProjectAction.down);
    expect((await read()).lists.keys.toList().sublist(1), [b, a]);
    await expectLater(
      store.manageList((await read()).inbox.id, ProjectAction.archive),
      throwsStateError,
    );
    final x = await store.createTask(
      const TaskFields('阅读', due: '2026-12-24', tags: 'abc', priority: 3),
      listId: a,
    );
    final y = await store.createTask(
      const TaskFields('整理', planned: '2026-12-23', notes: 'Note'),
      listId: a,
    );
    await store.reorder(y, 1);
    final board = await read();
    for (final order in [TaskOrder.manual, TaskOrder.due, TaskOrder.priority]) {
      expect(board.rows(order: order).first.node.id, x);
    }
    expect(board.rows(order: TaskOrder.planned).first.node.id, y);
    expect(board.rows(query: 'NOTE').single.node.id, y);
    expect(board.rows(query: 'ABC').single.node.id, x);
    await store.manageList(a, ProjectAction.archive);
    expect((await read()).rows(), isEmpty);
    expect((await read()).rows(historical: true, listId: a), hasLength(2));
    await store.manageList(a, ProjectAction.restore);
    expect((await read()).rows(), hasLength(2));
  });

  test('子树移动中途失败，全部业务行和基线日志回滚', () async {
    await open();
    final a = await add('甲');
    await add('乙', a);
    final dest = await store.createList('目标');
    final tasks = await db.select(db.tasks).get();
    final logs = await db.select(db.changes).get();
    await db.customStatement(
      """CREATE TEMP TRIGGER fail_move AFTER UPDATE ON tasks
      WHEN NEW.title='乙' BEGIN SELECT RAISE(FAIL,'move-failed'); END""",
    );
    await expectLater(
      store.move(a, dest, null),
      throwsA(predicate((e) => e.toString().contains('move-failed'))),
    );
    expect(await db.select(db.tasks).get(), tasks);
    expect(await db.select(db.changes).get(), logs);
  });

  test('完成、撤销、存档范围、回收站按批恢复，独立旧状态不被覆盖', () async {
    await open();
    final root = await add('根');
    final a = await add('已存', root);
    final b = await add('活动', root);
    final c = await add('已删', root);
    await store.changeState(root, Transition.complete);
    expect((await read()).rows(), hasLength(3));
    await store.changeState(root, Transition.undo);
    await store.changeState(a, Transition.archive);
    await store.changeState(c, Transition.delete);
    await store.changeState(root, Transition.archive, includeChildren: true);
    expect((await read()).rows(), isEmpty);
    await store.changeState(root, Transition.unarchive, includeChildren: true);
    expect((await read()).nodes[a]!.stage, Stage.archived);
    await store.changeState(b, Transition.complete);
    await store.changeState(root, Transition.delete);
    expect((await read()).rows(stage: Stage.trash), hasLength(4));
    await expectLater(
      store.changeState(b, Transition.restore),
      throwsStateError,
    );
    await store.changeState(root, Transition.restore);
    final board = await read();
    expect(board.nodes[b]!.stage, Stage.done);
    expect(board.nodes[c]!.stage, Stage.trash);
    expect(board.nodes[a]!.stage, Stage.archived);
    expect(board.nodes[root]!.stage, Stage.active);
  });
}
