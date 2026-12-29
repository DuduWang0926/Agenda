import 'dart:convert';
import 'dart:io';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

class _PhoneDatabase extends AgendaDatabase {
  _PhoneDatabase(super.executor);
}

void main() {
  setUpAll(tz.initializeTimeZones);
  late Directory dir;
  late LocalInbox pc, phone;
  late String id, a, b;
  var seq = 0;
  Future<LocalInbox> open(String name) async {
    final executor = NativeDatabase(File('${dir.path}/$name.sqlite'));
    final s = LocalInbox(
      name == 'pc' ? AgendaDatabase(executor) : _PhoneDatabase(executor),
      now: () => DateTime.utc(2026, 12, 28, 10),
      newId: () => '$name-${seq++}',
    );
    await s.initialize();
    return s;
  }

  Future<void> sync() async {
    final request = await pc.beginSync(b);
    final reply = await phone.acceptSync(a, request);
    await pc.finishSync(b, reply);
  }

  Future<TaskNode> node(LocalInbox s) async =>
      (await s.watchBoard().first).nodes[id]!;
  Future<void> edit(LocalInbox s, TaskFields f) async =>
      s.edit(await node(s), f);
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('agenda-sync-');
    pc = await open('pc');
    phone = await open('phone');
    a = pc.deviceId;
    b = phone.deviceId;
    id = await pc.createTask(const TaskFields('论文'));
    await sync();
  });
  tearDown(() async {
    await pc.db.close();
    await phone.db.close();
    await dir.delete(recursive: true);
  });

  test('T07 截止和备注合并，两次同步不产生新日志或通知', () async {
    await edit(pc, const TaskFields('论文', due: '2026-12-30'));
    await edit(phone, const TaskFields('论文', notes: '补图'));
    await sync();
    final count = (await pc.db.select(pc.db.changes).get()).length;
    expect(jsonDecode(await pc.beginSync(b))['rows'], isEmpty);
    await sync();
    for (final s in [pc, phone]) {
      final t = await node(s);
      expect(t.fields.notes, '补图');
      expect(t.fields.due, '2026-12-30');
      expect((await s.watchTasks().first).length, 1);
      expect((await s.db.select(s.db.changes).get()).length, count);
      expect(await s.claimAlerts(), isEmpty);
    }
    expect(await pc.pendingCount(b), 0);
    expect(await phone.pendingCount(a), 0);
    expect(await pc.lastSync(b), isNotNull);
  });

  test('断在对端提交后，重开双库重发，保留在途修改，拒绝旧批次', () async {
    await phone.createTask(const TaskFields('离线新增'));
    final request = await pc.beginSync(b);
    final reply = await phone.acceptSync(a, request);
    await pc.db.close();
    await phone.db.close();
    pc = await open('pc');
    phone = await open('phone');
    await edit(pc, const TaskFields('论文', notes: '新内容'));
    expect(await pc.beginSync(b), request);
    expect(await phone.acceptSync(a, request), reply);
    await pc.finishSync(b, reply);
    await pc.finishSync(b, reply);
    await sync();
    expect((await node(phone)).fields.notes, '新内容');
    expect(await pc.watchTasks().first, hasLength(2));
    await expectLater(phone.acceptSync(a, request), throwsStateError);
    await expectLater(pc.finishSync(b, reply), throwsStateError);
  });

  for (final deletion in [true, false]) {
    test(deletion ? '删除与编辑保留两版，选择删除后重放不复活' : '同字段选择本机，并保留另一端不同字段', () async {
      if (deletion) {
        await pc.changeState(id, Transition.delete);
      } else {
        await edit(pc, const TaskFields('论文', notes: '电脑', due: '2026-12-31'));
      }
      await edit(phone, const TaskFields('论文', notes: '手机'));
      final request = await pc.beginSync(b);
      late SyncConflict c;
      try {
        await phone.acceptSync(a, request);
        fail('应出现冲突');
      } on SyncConflicts catch (e) {
        c = e.items.single;
      }
      expect(c.local['notes'], '手机');
      expect(c.remote[deletion ? 'deleted' : 'notes'], deletion ? 1 : '电脑');
      final reply = await phone.acceptSync(
        a,
        request,
        takeRemote: {c.token: deletion},
      );
      await pc.finishSync(b, reply);
      await sync();
      for (final s in [pc, phone]) {
        final t = await node(s);
        if (deletion) {
          expect(t.stage, Stage.trash);
        } else {
          expect(t.fields.notes, '手机');
          expect(t.fields.due, '2026-12-31');
        }
      }
    });
  }

  test('两端独立展开同一系列，重放不增加期次', () async {
    final seed = await pc.createTask(
      const TaskFields('背词', planned: '2026-12-28'),
    );
    await pc.repeat(seed, Rule('2026-12-28', count: 75));
    await sync();
    await pc.expand('2027-03-31');
    await phone.expand('2027-03-07');
    await sync();
    await sync();
    for (final s in [pc, phone]) {
      final board = await s.watchBoard().first;
      expect(board.membership.length, 75);
      expect(board.nodes.length, 76);
    }
  });

  test('已到点的提醒在每台设备只领取一次，重放不会重复发出', () async {
    await pc.setRoutine(const Routine(enabled: true));
    await edit(
      pc,
      const TaskFields('论文', due: '2026-12-28', dueTime: '10:00', zone: 'UTC'),
    );
    await sync();
    expect(await pc.claimAlerts(), hasLength(1));
    await sync();
    expect(await phone.claimAlerts(), hasLength(1));
    await sync();
    for (final s in [pc, phone]) {
      expect(await s.claimAlerts(), isEmpty);
    }
  });

  test('关联无效整批回滚，原始请求仍能重试', () async {
    await pc.createTask(const TaskFields('新增'));
    final request = await pc.beginSync(b);
    final packet = jsonDecode(request);
    final rows = packet['rows'] as Map;
    rows.entries
            .firstWhere((e) => e.key.startsWith('tasks/'))
            .value['list_id'] =
        'missing';
    await expectLater(
      phone.acceptSync(a, jsonEncode(packet)),
      throwsA(isA<FormatException>()),
    );
    expect(await phone.watchTasks().first, hasLength(1));
    await sync();
    expect(await phone.watchTasks().first, hasLength(2));
  });
}
