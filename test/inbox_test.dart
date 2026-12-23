import 'dart:convert';
import 'dart:io';

import 'package:agenda/domain/inbox.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('标题去除首尾空白，保留中文、内部空格和标点，拒绝空标题', () {
    expect(TaskTitle('  复习  第 1 章！ ').value, '复习  第 1 章！');
    expect(() => TaskTitle(' \n\t　'), throwsFormatException);
  });

  late Directory directory;
  late AgendaDatabase db;
  late LocalInbox inbox;
  final instant = DateTime.utc(2026, 12, 23, 2, 23, 45, 123, 456);
  var counter = 0;

  void open() {
    db = AgendaDatabase(
      NativeDatabase(File('${directory.path}/agenda.sqlite')),
    );
    inbox = LocalInbox(db, now: () => instant, newId: () => 'id-${++counter}');
  }

  setUp(() async {
    counter = 0;
    directory = await Directory.systemTemp.createTemp('agenda-test-');
    open();
  });

  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  test('空库建 v2，仅标题添加后通知订阅，变更记录保留新增基线', () async {
    await inbox.initialize();
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      2,
    );
    final updates = expectLater(
      inbox.watchTasks(),
      emitsInOrder([isEmpty, hasLength(1)]),
    );
    expect(await inbox.watchTasks().first, isEmpty);
    await inbox.add(TaskTitle('  准备答辩  '));
    await updates;
    final task = (await inbox.watchTasks().first).single;
    final list = await db.select(db.taskLists).getSingle();
    final device = await db.select(db.localMetadata).getSingle();
    expect(task.title, '准备答辩');
    expect(task.createdAt, instant);
    expect(task.listId, list.id);
    expect(list.systemKey, 'inbox');
    final log = (await db.select(db.changes).get()).singleWhere(
      (e) => e.entityType == 'task',
    );
    expect(log.entityId, task.id);
    expect(log.deviceId, device.deviceId);
    expect(log.baseVersion, isNull);
    expect(log.version, 1);
    expect(log.beforeJson, isNull);
    final after = jsonDecode(log.afterJson) as Map<String, dynamic>;
    expect(after, containsPair('parentId', null));
    expect(after, containsPair('position', -1));
    expect(after, containsPair('title', '准备答辩'));
    expect(after, containsPair('listId', list.id));
    expect(after, containsPair('deleted', false));
  });

  test('反复初始化并关闭重开，任务、归属、设备、变更均不变', () async {
    await inbox.initialize();
    await inbox.add(TaskTitle('核对实习材料'));
    final saved = await db.select(db.tasks).getSingle();
    final device = await db.select(db.localMetadata).getSingle();
    final changes = await db.select(db.changes).get();
    expect(changes, hasLength(2));
    expect(saved.modifiedBy, device.deviceId);
    expect(saved.version, 1);
    expect(saved.deleted, isFalse);
    expect(saved.updatedUs, saved.createdUs);
    await inbox.initialize();
    await db.close();
    open();
    await inbox.initialize();
    await inbox.initialize();
    expect(await db.select(db.localMetadata).getSingle(), device);
    expect((await db.select(db.taskLists).getSingle()).id, saved.listId);
    expect(await db.select(db.tasks).getSingle(), saved);
    expect((await inbox.watchTasks().first).single.id, saved.id);
    expect(await db.select(db.changes).get(), changes);
  });

  test('首次初始化写日志失败，设备和收件箱也回滚，可重新初始化', () async {
    await db.customStatement("""
      CREATE TEMP TRIGGER init_fail AFTER INSERT ON changes
      BEGIN SELECT RAISE(FAIL, 'init-failed'); END
    """);
    await expectLater(
      inbox.initialize(),
      throwsA(predicate((e) => e.toString().contains('init-failed'))),
    );
    expect(await db.select(db.localMetadata).get(), isEmpty);
    expect(await db.select(db.taskLists).get(), isEmpty);
    expect(await db.select(db.changes).get(), isEmpty);
    await db.customStatement('DROP TRIGGER init_fail');
    await inbox.initialize();
    final list = await db.select(db.taskLists).getSingle();
    final change = await db.select(db.changes).getSingle();
    expect(change.entityId, list.id);
    expect(change.entityType, 'taskList');
    expect(
      change.deviceId,
      (await db.select(db.localMetadata).getSingle()).deviceId,
    );
  });

  test('数据库版本高于应用支持范围时拒绝降级', () async {
    await inbox.initialize();
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();
    open();
    await expectLater(inbox.initialize(), throwsUnsupportedError);
  });

  for (final table in ['tasks', 'changes']) {
    test('写入 $table 后提交前失败，两表回滚，重试仅新增一对记录', () async {
      await inbox.initialize();
      await inbox.add(TaskTitle('已有任务'));
      final beforeTasks = await db.select(db.tasks).get();
      final beforeLogs = await db.select(db.changes).get();
      // FAIL 保留此前已执行的写入，必须由外层事务回滚。
      await db.customStatement("""
        CREATE TEMP TRIGGER inject AFTER INSERT ON $table
        BEGIN SELECT RAISE(FAIL, 'injected'); END
      """);
      final title = TaskTitle('失败后重试');
      await expectLater(
        inbox.add(title),
        throwsA(predicate((e) => e.toString().contains('injected'))),
      );
      expect(await db.select(db.tasks).get(), beforeTasks);
      expect(await db.select(db.changes).get(), beforeLogs);
      await db.customStatement('DROP TRIGGER inject');
      await inbox.add(title);
      final rows = await inbox.watchTasks().first;
      final logs = await db.select(db.changes).get();
      expect(rows, hasLength(2));
      expect(rows.first.title, title.value);
      expect(logs, hasLength(beforeLogs.length + 1));
      expect(logs.where((log) => log.entityId == rows.first.id), hasLength(1));
    });
  }
}
