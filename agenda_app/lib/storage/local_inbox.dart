import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/inbox.dart';
import 'database.dart';

class LocalInbox implements Inbox {
  LocalInbox(this.db, {required this.now, required this.newId});

  final AgendaDatabase db;
  final Clock now;
  final IdGenerator newId;
  late String _deviceId;
  late String _listId;

  Future<void> initialize() async {
    final ids = await db.transaction(() async {
      final meta = await db.select(db.localMetadata).getSingleOrNull();
      final deviceId = meta?.deviceId ?? newId();
      if (meta == null) {
        await db
            .into(db.localMetadata)
            .insert(
              LocalMetadataCompanion.insert(
                singleton: const Value(1),
                deviceId: deviceId,
              ),
            );
      }

      const key = 'inbox';
      final existing = await (db.select(
        db.taskLists,
      )..where((l) => l.systemKey.equals(key))).getSingleOrNull();
      if (existing != null) return (deviceId, existing.id);

      final listId = newId();
      final time = now().microsecondsSinceEpoch;
      const name = '收件箱';
      await db
          .into(db.taskLists)
          .insert(
            TaskListsCompanion.insert(
              id: listId,
              systemKey: const Value(key),
              name: name,
              createdUs: time,
              updatedUs: time,
              version: 1,
              modifiedBy: deviceId,
            ),
          );
      await _recordCreation('taskList', listId, deviceId, time, {
        'name': name,
        'systemKey': key,
        'deleted': false,
      });
      return (deviceId, listId);
    });
    _deviceId = ids.$1;
    _listId = ids.$2;
  }

  @override
  Future<void> add(TaskTitle title) => db.transaction(() async {
    final id = newId();
    final time = now().microsecondsSinceEpoch;
    await db
        .into(db.tasks)
        .insert(
          TasksCompanion.insert(
            id: id,
            listId: _listId,
            title: title.value,
            createdUs: time,
            updatedUs: time,
            version: 1,
            modifiedBy: _deviceId,
          ),
        );
    await _recordCreation('task', id, _deviceId, time, {
      'title': title.value,
      'listId': _listId,
      'deleted': false,
    });
  });

  Future<void> _recordCreation(
    String type,
    String id,
    String deviceId,
    int time,
    Map<String, Object> fields,
  ) async {
    await db
        .into(db.changes)
        .insert(
          ChangesCompanion.insert(
            id: newId(),
            entityType: type,
            entityId: id,
            deviceId: deviceId,
            occurredUs: time,
            version: 1,
            afterJson: jsonEncode(fields),
          ),
        );
  }

  @override
  Stream<List<InboxTask>> watchTasks() {
    final query = db.select(db.tasks)
      ..where((t) => t.listId.equals(_listId) & t.deleted.not())
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdUs),
        (t) => OrderingTerm.desc(t.rowId),
      ]);
    return query
        .map(
          (t) => InboxTask(
            id: t.id,
            listId: t.listId,
            title: t.title,
            createdAt: DateTime.fromMicrosecondsSinceEpoch(
              t.createdUs,
              isUtc: true,
            ),
          ),
        )
        .watch();
  }
}
