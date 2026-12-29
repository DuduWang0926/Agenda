import 'dart:io';
import 'dart:ui' as ui;

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/platform/lan_sync.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';

Future<void> _writeQr(String invite) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xffffffff), ui.BlendMode.src)
    ..translate(64, 64);
  QrPainter(
    data: invite,
    version: QrVersions.auto,
    gapless: true,
  ).paint(canvas, const ui.Size.square(464));
  final image = await recorder.endRecording().toImage(592, 592);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  await File('build/p08-pair.png').writeAsBytes(data!.buffer.asUint8List());
  image.dispose();
}

void main() {
  test('Agenda isolated LAN host', () async {
    tz.initializeTimeZones();
    final s = LocalInbox(
      AgendaDatabase(NativeDatabase.memory()),
      now: DateTime.now,
      newId: const Uuid().v4,
    );
    await s.initialize();
    final id = await s.createTask(const TaskFields('P08-PC'));
    var l = LanSync(s, host: true);
    final approval = File('build/fixture-approval');
    await approval.writeAsString('');
    addTearDown(() async {
      l.dispose();
      await s.db.close();
    });
    await l.openInvite();
    expect(l.error, isNull);
    stdout.writeln('LAN fixture pin ${l.pin}');
    const ip = String.fromEnvironment('FIXTURE_IP');
    if (ip.isNotEmpty) {
      expect(l.addresses, contains(ip));
      l.selected = ip;
      await _writeQr(l.invite);
    }
    l.addListener(() {
      if (l.approving) stdout.writeln('Confirm fixture ${l.code}');
    });
    for (int i = 0; i < 600; i++) {
      if (i % 90 == 80 && l.peer == null) await l.openInvite();
      await Future<void>.delayed(const Duration(seconds: 1));
      if (l.approving &&
          approval.existsSync() &&
          approval.readAsStringSync().trim() == l.code) {
        l.approve(true);
        await approval.writeAsString('');
      }
      if (l.last != null) {
        stdout.writeln(
          'LAN received from ${l.address} ${(await s.watchTasks().first).length} ${l.error}',
        );
        expect(await s.watchTasks().first, hasLength(2));
        l.dispose();
        final node = (await s.watchBoard().first).nodes[id]!;
        await s.edit(node, const TaskFields('P08-PC', due: '2027-01-15'));
        // Keep the listener down past the client's 2 s delay and 5 s
        // connect timeout, even when TCP retries a dropped SYN.
        await Future<void>.delayed(const Duration(seconds: 10));
        l = LanSync(s, host: true);
        await l.load();
        expect(l.error, isNull);
        for (var tick = 0; tick < 60; tick++) {
          if (!l.busy && (await s.watchTasks().first).length == 3) break;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
        final board = await s.watchBoard().first;
        expect(board.nodes, hasLength(3));
        expect(
          board.nodes.values.map((n) => n.fields.title),
          contains('P08-confirm'),
        );
        expect(board.nodes[id]!.fields.notes, 'vivo offline');
        expect(board.nodes[id]!.fields.due, '2027-01-15');
        stdout.writeln('T07 recovered both edits');
        final victim = board.nodes.values.singleWhere(
          (n) => n.fields.title == 'P08-vivo',
        );
        await s.changeState(victim.id, Transition.delete);
        await s.edit(
          board.nodes[id]!,
          const TaskFields(
            'PC title',
            due: '2027-01-15',
            notes: 'vivo offline',
          ),
        );
        for (var i = 0; i < 120 && l.conflicts.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        }
        expect(l.conflicts, hasLength(2));
        final title = l.conflicts.singleWhere((c) => c.local['id'] == id);
        final deletion = l.conflicts.singleWhere(
          (c) => c.local['id'] == victim.id,
        );
        expect(title.local['title'], 'PC title');
        expect(title.remote['title'], 'phone title');
        expect(deletion.local['deleted'], 1);
        expect(deletion.remote['notes'], 'edited on phone');
        l.choices[title.token] = true;
        l.choices[deletion.token] = false;
        stdout.writeln(
          'Two conflicts verified, selected phone title and PC deletion.',
        );
        for (var i = 0; i < 120; i++) {
          if (!l.busy &&
              l.conflicts.isEmpty &&
              (await s.watchBoard().first).nodes.length == 4) {
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 150));
        }
        final resolved = await s.watchBoard().first;
        expect(resolved.nodes, hasLength(4));
        expect(resolved.nodes[id]!.fields.title, 'phone title');
        expect(resolved.nodes[victim.id]!.stage, Stage.trash);
        expect(
          resolved.nodes.values.map((n) => n.fields.title),
          contains('phone verified'),
        );
        stdout.writeln('Both devices agreed after replay, revoking phone.');
        await l.unlink();
        await l.openInvite();
        expect(l.listening, isTrue);
        await Future<void>.delayed(const Duration(seconds: 9));
        expect(await s.watchTasks().first, hasLength(3));
        expect(l.peer, isNull);
        stdout.writeln('Revoked. No additional rows.');
        return;
      }
    }
    fail('Timed out');
  }, timeout: const Timeout(Duration(minutes: 11)));
}
