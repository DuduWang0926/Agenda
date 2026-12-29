import 'dart:convert';
import 'dart:io';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/platform/auto_backup.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

class _Mobile extends AgendaDatabase {
  _Mobile(super.executor);
}

void main() {
  setUpAll(tz.initializeTimeZones);
  late Directory dir;
  late LocalInbox pc, phone;
  late DateTime now;
  var seq = 0;
  Future<LocalInbox> open(String name) async {
    final executor = NativeDatabase(File('${dir.path}/$name.sqlite'));
    final store = LocalInbox(
      name == 'pc' ? AgendaDatabase(executor) : _Mobile(executor),
      now: () => now,
      newId: () => '${name}_${seq++}',
    );
    await store.initialize();
    return store;
  }

  Future<Board> read(LocalInbox s) => s.watchBoard().first;
  Future<void> sync() async {
    final packet = await pc.beginSync(phone.deviceId);
    await pc.finishSync(
      phone.deviceId,
      await phone.acceptSync(pc.deviceId, packet),
    );
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('agenda-p09-');
    now = DateTime.utc(2026, 12, 29, 16, 30);
    pc = await open('pc');
    phone = await open('phone');
    await pc.configure(
      const DaySettings(zone: 'Asia/Shanghai', weighted: true),
    );
  });
  tearDown(() async {
    await pc.db.close();
    await phone.db.close();
    await dir.delete(recursive: true);
  });
  test('科研 + 未来 14 天截止 + 未完成，跨日、重启、同步和删除', () async {
    final list = await pc.createList('科研');
    final id = await pc.createTask(
      const TaskFields('报告', due: '2027-01-13'),
      listId: list,
    );
    await pc.createTask(const TaskFields('其他列表', due: '2027-01-12'));
    final lateId = await pc.createTask(
      const TaskFields('延期', due: '2027-01-14'),
      listId: list,
    );
    final done = await pc.createTask(
      const TaskFields('结束', due: '2027-01-02'),
      listId: list,
    );
    await pc.changeState(done, Transition.complete);
    await pc.saveFilter(TaskFilter('科研两周', listId: list, horizon: 14));
    await pc.db.close();
    pc = await open('pc');
    await sync();
    for (final store in [pc, phone]) {
      final b = await read(store);
      expect(b.filters.single.matches(DayView(b, now)), {id});
      expect(
        b.filters.single.matches(DayView(b, now.add(const Duration(days: 1)))),
        {id, lateId},
      );
    }
    await phone.saveFilter((await read(phone)).filters.single, remove: true);
    await sync();
    expect((await read(pc)).filters, isEmpty);
    expect((await read(pc)).nodes.length, 4);
  });

  test('按叶子分钟加权、归档排除、工时和附件跨设备去重', () async {
    final p = await pc.createTask(const TaskFields('父', minutes: 500));
    final child = await pc.createTask(
      const TaskFields('写作', minutes: 30, planned: '2026-12-30'),
      parentId: p,
    );
    await pc.createTask(const TaskFields('阅读', minutes: 90), parentId: p);
    final archived = await pc.createTask(
      const TaskFields('旧项', minutes: 120),
      parentId: p,
    );
    await pc.changeState(archived, Transition.archive);
    final file = await pc.attach(child, '数据.bin', [0, 1, 128, 255]);
    await pc.logMinutes(child, 40, now);
    await pc.changeState(child, Transition.complete);
    await sync();
    await sync();
    for (final s in [pc, phone]) {
      final b = await read(s);
      expect(b.progress(p), (30, 120));
      expect(b.attachments.single.taskId, child);
      expect(await s.readAttachment(file), [0, 1, 128, 255]);
      final review = await s.review('2026-12-30', 1);
      expect(review.actual, 40);
      expect(review.estimated, 30);
      expect(review.deviation, 10);
    }
    await phone.detach(file);
    await sync();
    expect((await read(pc)).attachments, isEmpty);
    expect((await read(pc)).nodes, hasLength(4));
  });

  test('完成后按显示时区生成下一期，撤销、重做、次数和跨端稳定身份', () async {
    final seed = await pc.createTask(
      const TaskFields('随访', planned: '2026-12-10', due: '2026-12-12'),
    );
    await pc.repeat(
      seed,
      Rule('2026-12-10', freq: 'AFTER', interval: 3, count: 2),
    );
    await pc.expand('2030-12-31');
    expect((await read(pc)).nodes, hasLength(1));
    await sync();
    await pc.changeState(seed, Transition.complete);
    await phone.changeState(seed, Transition.complete);
    await sync();
    final b = await read(pc);
    final next = b.nodes.values.singleWhere((n) => n.id != seed);
    expect(next.fields.planned, '2027-01-02');
    expect(next.fields.due, '2027-01-04');
    await pc.changeState(seed, Transition.undo);
    expect((await read(pc)).hidden, contains(next.id));
    now = now.add(const Duration(days: 1));
    await pc.changeState(seed, Transition.complete);
    expect((await read(pc)).nodes[next.id]!.fields.planned, '2027-01-03');
    await pc.changeState(seed, Transition.undo);
    expect((await read(pc)).hidden, contains(next.id));
    await pc.changeState(seed, Transition.complete);
    await pc.changeState(next.id, Transition.complete);
    await sync();
    await sync();
    expect((await read(phone)).nodes, hasLength(2));
  });

  test('定时补做、轮换、空库还原附件与跳过例外，损坏时保留旧库', () async {
    final id = await pc.createTask(
      const TaskFields('例会', planned: '2026-12-30'),
    );
    final file = await pc.attach(id, '原文.txt', utf8.encode('研究记录'));
    await pc.repeat(id, Rule('2026-12-30', count: 3));
    final series = (await read(pc)).series.single;
    await pc.control(series.id, '跳过本次', member: series.members['2026-12-31']);
    await pc.saveFilter(const TaskFilter('例会', query: '例会'));
    final folder = Directory('${dir.path}/backups');
    AutoBackup manager() => AutoBackup(pc, folder, () => now);
    var scheduler = manager();
    addTearDown(() => scheduler.dispose());
    await scheduler.start();
    expect(scheduler.snapshots, isEmpty);
    await scheduler.configure(24);
    expect(scheduler.error, isNull);
    await scheduler.check();
    expect(scheduler.snapshots, hasLength(1));
    scheduler.dispose();
    now = now.add(const Duration(days: 3));
    scheduler = manager();
    await scheduler.start();
    expect(scheduler.snapshots, hasLength(2));
    final userFile = await File('${folder.path}/manual.agenda')
        .writeAsString('user');
    for (var i = 0; i < 7; i++) {
      now = now.add(const Duration(days: 1));
      await scheduler.check();
    }
    expect(scheduler.snapshots, hasLength(7));
    expect(await userFile.readAsString(), 'user');
    final data = await scheduler.snapshots.first.readAsString();
    await phone.restore(data);
    final restored = await read(phone);
    expect(restored.filters.single.query, '例会');
    expect(restored.hidden, contains(series.members['2026-12-31']));
    expect(utf8.decode(await phone.readAttachment(file)), '研究记录');
    final body = jsonDecode(jsonDecode(data)['data']);
    body['tables']['task_files'][0]['content'] = 'AAAA';
    final payload = jsonEncode(body);
    final broken = jsonEncode({
      'data': payload,
      'sha256': sha256.convert(utf8.encode(payload)).toString(),
    });
    await expectLater(phone.restore(broken), throwsFormatException);
    expect(await phone.backup(), data);
    await scheduler.configure(0);
    expect(scheduler.next, isNull);
  });

  test('P08 提交后丢失回执，两端升级仍能重试旧批次', () async {
    await pc.configure(const DaySettings(zone: 'UTC'));
    final id = await pc.createTask(const TaskFields('断点'));
    final request = await pc.beginSync(phone.deviceId);
    await phone.acceptSync(pc.deviceId, request);
    for (final s in [pc, phone]) {
      final row = await s.db
          .customSelect('SELECT state FROM sync_peers')
          .getSingle();
      final state = jsonDecode(row.read<String>('state'));
      state['base']['preferences/day']?.remove('weighted');
      final field = s == pc ? 'pending' : 'reply';
      final packet = jsonDecode(state[field]);
      packet['schema'] = 6;
      packet['rows']['preferences/day'].remove('weighted');
      state[field] = jsonEncode(packet);
      if (s == phone) state['digest'] = 'old';
      await s.db.customStatement('UPDATE sync_peers SET state=?', [
        jsonEncode(state),
      ]);
    }
    await sync();
    await sync();
    expect((await read(phone)).nodes.keys, [id]);
    expect(await pc.pendingCount(phone.deviceId), 0);
    expect(await phone.pendingCount(pc.deviceId), 0);
  });

  test('自动备份失败保留上一份，重试不会覆盖同名文件', () async {
    final folder = Directory('${dir.path}/rotation');
    final backups = AutoBackup(pc, folder, () => now);
    addTearDown(backups.dispose);
    await backups.configure(1);
    final first = backups.snapshots.single;
    final data = await first.readAsString();
    await pc.createTask(const TaskFields('重试后的记录'));
    now = now.add(const Duration(hours: 1));
    final interrupted = await File(
      '${folder.path}/Agenda-auto-${now.microsecondsSinceEpoch}.agenda.tmp',
    ).writeAsString('partial');
    await backups.check();
    expect(backups.error, isNotNull);
    expect(await first.readAsString(), data);
    expect(await interrupted.readAsString(), 'partial');
    now = now.add(const Duration(minutes: 1));
    await Future.wait([backups.check(), backups.check()]);
    expect(backups.error, isNull);
    expect(backups.snapshots, hasLength(2));
    await phone.restore(await backups.snapshots.first.readAsString());
    expect((await read(phone)).nodes.values.single.fields.title, '重试后的记录');
  });

  test('完成后重复按结束日期停止，暂停恢复时补做且不会覆盖已修改的下一期', () async {
    final id = await pc.createTask(
      const TaskFields('练习', planned: '2026-12-30'),
    );
    await pc.repeat(
      id,
      Rule('2026-12-30', freq: 'AFTER', interval: 2, until: '2027-01-01'),
    );
    final series = (await read(pc)).series.single;
    await pc.control(series.id, '暂停');
    await pc.changeState(id, Transition.complete);
    expect((await read(pc)).nodes, hasLength(1));
    await pc.control(series.id, '恢复');
    final next = (await read(pc)).nodes.values.singleWhere((n) => n.id != id);
    await pc.edit(next, next.fields.withTitle('另一期'));
    await expectLater(pc.changeState(id, Transition.undo), throwsStateError);
    now = now.add(const Duration(days: 3));
    await pc.changeState(next.id, Transition.complete);
    expect((await read(pc)).nodes, hasLength(2));
  });

  test('v6 数据库与备份升级保留原数据和叶子计数方式', () async {
    final id = await pc.createTask(const TaskFields('P08 数据'));
    final old = jsonDecode(jsonDecode(await pc.backup())['data']);
    old['schema'] = 6;
    old['tables']['preferences'][0].remove('weighted');
    for (final name in ['saved_filters', 'task_files']) {
      old['tables'].remove(name);
      await pc.db.customStatement('DROP TABLE $name');
    }
    await pc.db.customStatement('ALTER TABLE preferences DROP COLUMN weighted');
    await pc.db.customStatement('PRAGMA user_version=6');
    await pc.db.close();
    pc = await open('pc');
    final data = jsonEncode(old);
    await phone.restore(
      jsonEncode({
        'data': data,
        'sha256': sha256.convert(utf8.encode(data)).toString(),
      }),
    );
    for (final s in [pc, phone]) {
      final b = await read(s);
      expect(b.nodes[id]!.fields.title, 'P08 数据');
      expect(b.settings.weighted, isFalse);
      expect(b.attachments, isEmpty);
      expect(b.filters, isEmpty);
    }
  });
}
