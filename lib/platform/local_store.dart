import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'feeds.dart';
import '../storage/database.dart';
import '../storage/local_inbox.dart';

Future<Directory> _dataDirectory() async {
  final override = Platform.environment['AGENDA_DATA_DIR'];
  if (override == null || override.isEmpty) {
    final base = await getApplicationSupportDirectory();
    if (localTest) {
      return Directory('${base.path}/LocalTest').create(recursive: true);
    }
    return base;
  }
  return Directory(override).create(recursive: true);
}

Future<File> desktopLayoutFile() async =>
    File('${(await _dataDirectory()).path}/desktop-layout.json');

Future<LocalInbox> openLocalInbox() async {
  final directory = await _dataDirectory();
  final database = AgendaDatabase(
    driftDatabase(
      name: 'agenda',
      native: DriftNativeOptions(
        databaseDirectory: () async => directory,
        tempDirectoryPath: () async => directory.path,
      ),
    ),
  );
  final inbox = LocalInbox(database, now: DateTime.now, newId: const Uuid().v4);
  try {
    await inbox.initialize();
    return inbox;
  } catch (_) {
    await database.close();
    rethrow;
  }
}

DateTime deviceTime(DateTime utc) => utc.toLocal();
