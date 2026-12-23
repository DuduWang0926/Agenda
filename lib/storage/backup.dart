part of 'local_inbox.dart';

// Always isolate preview writes from the live executor.
class _PreviewDatabase extends AgendaDatabase {
  _PreviewDatabase() : super(NativeDatabase.memory());
}

// Read identifiers only from Drift's schema. Backup contents are bound values.
extension _Backups on LocalInbox {
  List<TableInfo> get _tables => [
    db.taskLists,
    db.tasks,
    db.preferences,
    db.planners,
    db.appointments,
    db.milestones,
    db.changes,
  ];
  String _columns(TableInfo table) =>
      table.$columns.map((c) => '"${c.$name}"').join(',');
  Future<String> _export() async {
    final tables = <String, dynamic>{};
    for (final t in _tables) {
      final rows = await db
          .customSelect(
            'SELECT ${_columns(t)} FROM "${t.actualTableName}" ORDER BY rowid',
          )
          .get();
      tables[t.actualTableName] = rows.map((r) => r.data).toList();
    }
    final body = jsonEncode({
      'format': 'Agenda',
      'version': 1,
      'schema': db.schemaVersion,
      'tables': tables,
    });
    return jsonEncode({
      'sha256': sha256.convert(utf8.encode(body)).toString(),
      'data': body,
    });
  }

  Map<String, dynamic> _decode(String data) {
    final file = jsonDecode(data);
    final body = file['data'] as String;
    if (file['sha256'] != sha256.convert(utf8.encode(body)).toString()) {
      throw const FormatException('校验失败，备份文件已损坏');
    }
    final decoded = jsonDecode(body);
    if (decoded['format'] != 'Agenda' ||
        decoded['version'] != 1 ||
        decoded['schema'] != db.schemaVersion) {
      throw const FormatException('不支持此备份版本');
    }
    final tables = decoded['tables'] as Map<String, dynamic>;
    if (tables.length != _tables.length) throw const FormatException('备份表不完整');
    return tables;
  }

  Future<Map<String, int>> _check(String data) async {
    final temp = LocalInbox(_PreviewDatabase(), now: now, newId: newId);
    try {
      final tables = _decode(data);
      await temp.db.transaction(() => temp._replace(tables));
      return {for (final t in tables.entries) t.key: (t.value as List).length};
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('备份数据或关联无效，无法恢复');
    } finally {
      await temp.db.close();
    }
  }

  Future<String> _replace(Map<String, dynamic> tables) async {
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in _tables.reversed) {
      await db.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    for (final t in _tables) {
      final columns = t.$columns.map((c) => c.$name).toList();
      final placeholders = List.filled(columns.length, '?').join(',');
      final sql =
          'INSERT INTO "${t.actualTableName}" (${_columns(t)}) VALUES ($placeholders)';
      for (final row in tables[t.actualTableName] as List) {
        if (row is! Map ||
            row.length != columns.length ||
            !columns.every(row.containsKey)) {
          throw const FormatException('记录字段不匹配');
        }
        await db.customStatement(sql, [for (final key in columns) row[key]]);
      }
    }
    if ((await db.customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
      throw const FormatException('关联缺失');
    }
    final board = (await _read(dashboard: true)).board;
    if (board.inbox.archived) throw const FormatException('收件箱不可用');
    board.settings.validate();
    final seen = <String>{};
    for (final node in board.nodes.values) {
      node.fields.validate();
      if (!board.lists.containsKey(node.listId)) {
        throw const FormatException('列表缺失');
      }
      if (node.parentId != null &&
          board.nodes[node.parentId]?.listId != node.listId) {
        throw const FormatException('父任务所属列表不匹配');
      }
      if (node.parentId == null) {
        seen.addAll(board.subtree(node.id).map((n) => n.id));
      }
    }
    if (seen.length != board.nodes.length) {
      throw const FormatException('任务树存在环');
    }
    for (final e in board.blocks.values) {
      e.validate();
      if (!board.calendars.any((c) => c.id == e.calendarId)) {
        throw const FormatException('日历缺失');
      }
    }
    for (final c in board.countdowns) {
      if ([c.target, c.taskId, c.eventId].whereType<String>().length != 1) {
        throw const FormatException('倒数日来源错误');
      }
      if (c.target != null) parseDay(c.target!);
    }
    for (final log in await db.select(db.changes).get()) {
      jsonDecode(log.afterJson) as Map;
      if (log.beforeJson != null) jsonDecode(log.beforeJson!) as Map;
    }
    db.notifyUpdates({for (final t in _tables) TableUpdate.onTable(t)});
    return board.inbox.id;
  }
}
