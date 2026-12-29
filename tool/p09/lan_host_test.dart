import 'dart:io';

import 'package:agenda/platform/lan_sync.dart';

import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  test('P09 real LAN', () async {
    final s = await fixture(1);
    final l = LanSync(s, host: true);
    addTearDown(() async {
      l.dispose();
      await s.db.close();
    });
    final approval = File('build/p09-approval');
    await approval.writeAsString('');
    await l.openInvite();
    expect(l.error, isNull);
    stdout.writeln('P09 pin ${l.pin}');
    l.addListener(() {
      if (l.approving) stdout.writeln('P09 confirm ${l.code}');
    });
    for (var i = 0; i < 900; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (l.approving && approval.readAsStringSync().trim() == l.code) {
        l.approve(true);
      }
      if (l.last != null &&
          (await s.watchBoard().first).attachments.length == 4) {
        await verify(s);
        stdout.writeln('PASS host 4 files 20 MiB');
        await Future<void>.delayed(const Duration(seconds: 15));
        await verify(s);
        return;
      }
    }
    fail('timeout ${l.error}');
  }, timeout: const Timeout(Duration(minutes: 4)));
}
