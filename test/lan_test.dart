import 'dart:io';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/platform/lan_sync.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

class _Other extends AgendaDatabase {
  _Other() : super(NativeDatabase.memory());
}

void main() {
  setUpAll(tz.initializeTimeZones);
  test('TLS pin, explicit approval, restart, bidirectional exchange and revocation', () async {
    final temp = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = temp.port;
    await temp.close();
    int n = 0;
    Future<LocalInbox> open(AgendaDatabase db) async {
      final s = LocalInbox(db, now: DateTime.now, newId: () => 'test-${n++}');
      await s.initialize();
      addTearDown(db.close);
      return s;
    }

    final pc = await open(AgendaDatabase(NativeDatabase.memory()));
    final mobile = await open(_Other());
    LanSync service(LocalInbox s) =>
        LanSync(s, host: s == pc, port: port, automatic: false);
    var host = service(pc), phone = service(mobile);
    addTearDown(() {
      host.dispose();
      phone.dispose();
    });
    await host.openInvite();
    expect(host.error, isNull);
    host.selected = '127.0.0.1';
    final invite = host.invite;
    await phone.pair('agenda1 127.0.0.1 AAAAAAAAAAAAAAAAAAAAAA');
    expect(phone.peer, isNull);
    expect(host.approving, isFalse);
    void refuse() {
      if (host.approving) host.approve(false);
    }

    host.addListener(refuse);
    await phone.pair(invite);
    expect(phone.peer, isNull);
    host.removeListener(refuse);
    String? code;
    host.addListener(() {
      if (host.approving) {
        code = host.code;
        host.approve(true);
      }
    });
    await phone.pair(invite);
    expect(phone.error, isNull);
    expect(code, hasLength(6));
    expect(phone.peer, pc.deviceId);
    final id = await pc.createTask(const TaskFields('Windows'));
    await mobile.createTask(const TaskFields('vivo'));
    await phone.sync();
    expect(phone.error, isNull);
    expect(await pc.watchTasks().first, hasLength(2));
    expect(await mobile.watchTasks().first, hasLength(2));
    host.dispose();
    phone.dispose();
    host = service(pc);
    phone = service(mobile);
    await host.load();
    await phone.load();
    expect(host.error, isNull);
    await pc.edit(
      (await pc.watchBoard().first).nodes[id]!,
      const TaskFields('电脑'),
    );
    await mobile.edit(
      (await mobile.watchBoard().first).nodes[id]!,
      const TaskFields('手机'),
    );
    await phone.sync();
    final conflict = host.conflicts.single;
    host.choices[conflict.token] = true;
    await phone.sync();
    expect(phone.error, isNull);
    expect((await pc.watchBoard().first).nodes[id]!.fields.title, '手机');
    host.dispose();
    phone.dispose();
    // Separate loopback interfaces stand in for two LAN adapters. Replace
    // the cached endpoint to exercise the query, response and TLS reconnect.
    host = LanSync(
      pc,
      host: true,
      port: port,
      discoveryInterface: InternetAddress.loopbackIPv4,
    );
    phone = LanSync(
      mobile,
      host: false,
      port: port,
      discoveryInterface: InternetAddress('127.0.0.2'),
      discoveryTarget: InternetAddress.loopbackIPv4,
    );
    await mobile.db.customStatement(
      "UPDATE lan_identity SET config=replace(config,'127.0.0.1','invalid')",
    );
    await host.load();
    await phone.load();
    for (
      var i = 0;
      i < 100 && (phone.busy || phone.address != '127.0.0.1');
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(host.discoveryError, isNull);
    expect(phone.discoveryError, isNull);
    expect(phone.address, '127.0.0.1', reason: phone.error);
    expect(phone.error, isNull);
    await host.unlink();
    await host.openInvite();
    await mobile.createTask(const TaskFields('已取消授权'));
    await phone.sync();
    expect(phone.error, isNotNull);
    expect(await pc.watchTasks().first, hasLength(2));
  });
}
