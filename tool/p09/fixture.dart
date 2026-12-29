import 'dart:typed_data';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';

Uint8List sample(int value) =>
    Uint8List(5 * 1024 * 1024)..fillRange(0, 5 * 1024 * 1024, value);
Future<LocalInbox> fixture(int start) async {
  tz.initializeTimeZones();
  final s = LocalInbox(
    AgendaDatabase(NativeDatabase.memory()),
    now: DateTime.now,
    newId: const Uuid().v4,
  );
  await s.initialize();
  final id = await s.createTask(TaskFields('P09-$start'));
  for (final i in [start, start + 1]) {
    await s.attach(id, '$i.bin', sample(i));
  }
  return s;
}

Future<void> verify(LocalInbox s) async {
  final b = await s.watchBoard().first;
  if (b.nodes.length != 2 || b.attachments.length != 4) {
    throw StateError('Counts');
  }
  for (var i = 1; i <= 4; i++) {
    final a = b.attachments.singleWhere((a) => a.name == '$i.bin');
    final data = await s.readAttachment(a.id);
    if (data.length != 5 * 1024 * 1024 ||
        data.any((v) => v != i) ||
        b.nodes[a.taskId]?.fields.title != 'P09-${i <= 2 ? 1 : 3}') {
      throw StateError(a.name);
    }
  }
}
