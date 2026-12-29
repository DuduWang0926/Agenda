part of 'local_inbox.dart';

typedef _Json = Map<String, dynamic>;

String _stableKey(String kind, String a, String b) =>
    '$kind-${sha256.convert(utf8.encode(jsonEncode([a, b])))}';

bool _equal(dynamic a, dynamic b) => jsonEncode(a) == jsonEncode(b);

/// Choices are bound to the exact two versions shown to the user.
class SyncConflict {
  SyncConflict(this.key, this.fields, this.local, this.remote);
  final String key;
  final List<String> fields;
  final Map<String, dynamic> local, remote;
  String get token => _stableKey(key, jsonEncode(local), jsonEncode(remote));
}

class SyncConflicts implements Exception {
  SyncConflicts(this.items);
  final List<SyncConflict> items;
}

const _metadata = {'created_us', 'updated_us', 'modified_by', 'version'};
const _inboxAlias = '@agenda/inbox';

_Json _content(_Json row) =>
    Map.of(row)..removeWhere((k, _) => _metadata.contains(k));

// Related columns form one logical value. Never synthesize a due time from
// one device and an unrelated date/zone from the other.
const _groups = [
  {'due', 'due_time', 'zone'},
  {'starts', 'ends', 'all_day', 'zone'},
  {'list_id', 'parent_id', 'position'},
  {'completed_us', 'archived_us', 'archive_group'},
  {'target', 'event_id', 'task_id'},
];

// A week view and a month view can materialize different horizons offline.
// Only union append-only membership. Rule edits still need explicit review.
String? _mergeMembers(String prior, String left, String right) {
  final maps = <_Json>[];
  final definitions = <_Json>[];
  for (final payload in [prior, left, right]) {
    final definition = jsonDecode(payload) as _Json;
    maps.add(definition.remove('members') as _Json);
    definitions.add(definition);
  }
  if (definitions.skip(1).any((d) => !_equal(d, definitions.first))) {
    return null;
  }
  final members = Map.of(maps.first);
  for (final map in maps.skip(1)) {
    if (!map.keys.toSet().containsAll(maps.first.keys)) return null;
    for (final e in map.entries) {
      if (members.containsKey(e.key) && members[e.key] != e.value) return null;
      members[e.key] = e.value;
    }
  }
  return jsonEncode({...definitions.first, 'members': members});
}

_Json _mergeRows(
  _Json base,
  _Json local,
  _Json remote,
  Map<String, bool> takeRemote,
  String writer,
  int time,
) {
  final result = <String, dynamic>{...local};
  final conflicts = <SyncConflict>[];
  for (final key in remote.keys) {
    final _Json? a = local[key], b = remote[key], old = base[key];
    if (b == null) throw const FormatException('无效的同步记录');
    if (a == null || _equal(a, b)) {
      result[key] = b;
      continue;
    }
    if (key.startsWith('changes/')) throw const FormatException('历史记录 ID 冲突');
    final x = _content(a),
        y = _content(b),
        prior = old == null ? null : _content(old);
    if (_equal(x, y)) {
      result[key] = (a['version'] as int) > (b['version'] as int) ? a : b;
      continue;
    }
    if (_equal(x, prior)) {
      result[key] = b;
      continue;
    }
    if (_equal(y, prior)) continue;
    final whole = prior == null || x['deleted'] != y['deleted'];
    final fields = <String>{};
    final merged = Map.of(a);
    if (whole) {
      fields.addAll(x.keys.where((k) => x[k] != y[k]));
    } else {
      final remaining = x.keys.toSet();
      for (final group in [
        ..._groups,
        for (final k in x.keys) {k},
      ]) {
        if (group.contains('due') && !x.containsKey('due')) continue;
        if (group.contains('starts') && !x.containsKey('starts')) continue;
        final keys = remaining.intersection(group);
        remaining.removeAll(keys);
        if (!keys.any((k) => y[k] != prior[k])) continue;
        if (keys.any((k) => x[k] != prior[k]) &&
            keys.any((k) => x[k] != y[k])) {
          fields.addAll(keys);
        } else {
          for (final k in keys) {
            merged[k] = y[k];
          }
        }
      }
    }
    if (!whole && key.startsWith('cycles/') && fields.contains('payload')) {
      final combined = _mergeMembers(
        prior['payload'],
        x['payload'],
        y['payload'],
      );
      if (combined != null) {
        merged['payload'] = combined;
        fields.remove('payload');
      }
    }
    if (fields.isNotEmpty) {
      final conflict = SyncConflict(key, fields.toList(), a, b);
      final choice = takeRemote[conflict.token];
      if (choice == null) {
        conflicts.add(conflict);
        continue;
      }
      if (choice) {
        for (final k in fields) {
          merged[k] = b[k];
        }
      }
    }
    result[key] = merged
      ..['version'] =
          1 +
          ((a['version'] as int) > (b['version'] as int)
              ? a['version']
              : b['version'] as int)
      ..['updated_us'] = time
      ..['modified_by'] = writer;
  }
  if (conflicts.isNotEmpty) throw SyncConflicts(conflicts);
  return result;
}

extension IncrementalSync on LocalInbox {
  String get deviceId => _deviceId;

  Future<_Json> _checkpoint(String peer) async {
    if (peer.isEmpty || peer == _deviceId) throw ArgumentError('设备标识无效');
    final row = await db
        .customSelect(
          'SELECT state FROM sync_peers WHERE peer=?',
          variables: [Variable.withString(peer)],
        )
        .getSingleOrNull();
    if (row == null) return {'base': <String, dynamic>{}, 'round': 0};
    final state = jsonDecode(row.read<String>('state')) as _Json;
    _upgradePreferences(state['base']);
    if (state['pending'] != null) {
      state['pending'] = _upgradePacket(state['pending']);
    }
    return state;
  }

  void _upgradePreferences(_Json rows) {
    final _Json? old = rows['preferences/day'];
    if (old != null && !old.containsKey('weighted')) {
      rows['preferences/day'] = {
        for (final col in db.preferences.$columns)
          col.$name: col.$name == 'weighted' ? 0 : old[col.$name],
      };
    }
  }

  String _upgradePacket(String raw) {
    final packet = jsonDecode(raw) as _Json;
    if (packet['schema'] != 6) return raw;
    _upgradePreferences(packet['rows']);
    packet['schema'] = 7;
    return jsonEncode(packet);
  }

  Future<void> _persist(String peer, _Json state) {
    // Attachments are immutable. Only outstanding packets need a byte copy.
    for (final e in (state['base'] as _Json).entries) {
      if (e.key.startsWith('task_files/')) (e.value as _Json).remove('content');
    }
    return db.customStatement(
      'INSERT OR REPLACE INTO sync_peers(peer,state) VALUES(?,?)',
      [peer, jsonEncode(state)],
    );
  }

  // Only translate actual foreign keys, never arbitrary text in notes/titles.
  void _translate(String table, _Json row, String from, String to) {
    for (final key in ['list_id', 'project_id']) {
      if (row[key] == from) row[key] = to;
    }
    if (table == 'cycles') {
      final payload = jsonDecode(row['payload']) as _Json;
      for (final seed in (payload['seeds'] as Map).values.whereType<Map>()) {
        if (seed['listId'] == from) seed['listId'] = to;
      }
      row['payload'] = jsonEncode(payload);
    }
    if (table == 'changes' &&
        ['task', 'work', 'filter'].contains(row['entity_type'])) {
      for (final k in ['before_json', 'after_json']) {
        if (row[k] == null) continue;
        final patch = jsonDecode(row[k]) as _Json;
        for (final name in ['listId', 'projectId']) {
          if (patch[name] == from) patch[name] = to;
        }
        row[k] = jsonEncode(patch);
      }
    }
  }

  Future<_Json> _delta(
    _Json base, {
    bool batch = false,
    bool countOnly = false,
  }) async {
    final rows = <String, dynamic>{};
    // Leave space in the 32 MiB reply for both peers and base64 overhead.
    // Deferred files stay dirty and are retried in the next round.
    var remaining = attachmentLimit;
    for (final t in _tables) {
      if (t == db.alarmMarks) continue;
      final name = t.actualTableName;
      final columns = t == db.taskFiles
          ? 'id, version, digest, deleted, size'
          : _columns(t);
      for (final record
          in await db.customSelect('SELECT $columns FROM "$name"').get()) {
        var row = Map<String, dynamic>.of(record.data);
        final key = '$name/${row['id']}';
        if (t == db.taskFiles) {
          final _Json? prior = base[key];
          if (prior != null && row.keys.every((k) => row[k] == prior[k])) {
            continue;
          }
          if (countOnly) {
            rows[key] = row;
            continue;
          }
          if (batch) {
            final size = row['size'] as int;
            if (size > remaining) continue;
            remaining -= size;
          }
          row = Map.of(
            (await db
                    .customSelect(
                      'SELECT ${_columns(t)} FROM task_files WHERE id=?',
                      variables: [Variable.withString(row['id'])],
                    )
                    .getSingle())
                .data,
          );
        }
        if (t == db.taskLists && row['id'] == _listId) continue;
        if (t == db.changes &&
            (row['entity_type'] == 'alarm' ||
                row['entity_type'] == 'taskList' &&
                    row['entity_id'] == _listId)) {
          continue;
        }
        _translate(name, row, _listId, _inboxAlias);
        if (_equal(base[key], row)) continue;
        rows[key] = row;
      }
    }
    return rows;
  }

  Future<int> pendingCount(String peer) => db.transaction(
    () async => (await _delta(
      (await _checkpoint(peer))['base'],
      countOnly: true,
    )).length,
  );

  Future<DateTime?> lastSync(String peer) async {
    final int? stamp = (await _checkpoint(peer))['time'];
    return stamp == null ? null : DateTime.fromMicrosecondsSinceEpoch(stamp);
  }

  Future<String> beginSync(String peer) => db.transaction(() async {
    final state = await _checkpoint(peer);
    if (state['pending'] != null) return state['pending'] as String;
    final request = jsonEncode({
      'from': deviceId,
      'to': peer,
      'schema': db.schemaVersion,
      'round': state['round'] + 1,
      'id': newId(),
      'rows': await _delta(state['base'], batch: true),
    });
    state['pending'] = request;
    await _persist(peer, state);
    return request;
  });

  _Json _packet(String peer, String raw) {
    final p = jsonDecode(raw) as _Json;
    if (p['from'] != peer ||
        p['to'] != deviceId ||
        p['schema'] != db.schemaVersion ||
        p['id'] is! String ||
        p['rows'] is! _Json ||
        p['round'] is! int) {
      throw const FormatException('同步设备或版本不匹配');
    }
    return p;
  }

  /// Caller must authenticate the peer before dispatch. One stable initiator
  /// per pair. Duplicate delivery returns the original committed result.
  Future<String> acceptSync(
    String peer,
    String raw, {
    Map<String, bool> takeRemote = const {},
  }) => db.transaction(() async {
    final request = _packet(peer, raw);
    final state = await _checkpoint(peer);
    if (state['pending'] != null) throw StateError('已有本机发起的同步等待完成');
    if (request['round'] == state['round'] && state['reply'] != null) {
      final String cached = state['reply'];
      if (state['digest'] == sha256.convert(utf8.encode(raw)).toString()) {
        return cached;
      }
      // P08 committed this exact round but its acknowledgement was lost
      // before both installations were upgraded.
      final old = jsonDecode(cached) as _Json;
      if (old['schema'] == 6 && old['id'] == request['id']) {
        return _upgradePacket(cached);
      }
    }
    if (request['round'] != state['round'] + 1) throw StateError('同步批次过期或缺失');
    final _Json base = state['base'];
    final local = await _delta(base, batch: true);
    final rows = _mergeRows(
      base,
      local,
      request['rows'],
      takeRemote,
      deviceId,
      _time,
    );
    final reply = jsonEncode({
      ...request,
      'from': deviceId,
      'to': peer,
      'rows': rows,
    });
    await _applyRows(rows, local);
    base.addAll(rows);
    state
      ..['round'] = request['round']
      ..['time'] = _time
      ..['reply'] = reply
      ..['digest'] = sha256.convert(utf8.encode(raw)).toString();
    await _persist(peer, state);
    return reply;
  });

  Future<void> finishSync(
    String peer,
    String raw, {
    Map<String, bool> takeRemote = const {},
  }) => db.transaction(() async {
    final reply = _packet(peer, raw);
    final state = await _checkpoint(peer);
    if (reply['round'] == state['round'] && reply['id'] == state['done']) {
      return;
    }
    if (state['pending'] == null) throw StateError('没有待处理的同步请求');
    final request = jsonDecode(state['pending']) as _Json;
    if (request['id'] != reply['id'] || request['round'] != reply['round']) {
      throw StateError('同步回执不匹配');
    }
    final _Json base = state['base'], rows = reply['rows'];
    if (!rows.keys.toSet().containsAll((request['rows'] as Map).keys)) {
      throw const FormatException('回执缺少记录');
    }
    // Edits made while offline after sending remain dirty for the next round.
    final sent = <String, dynamic>{...base, ...request['rows'] as _Json};
    final later = await _delta(sent);
    final merged = _mergeRows(sent, later, rows, takeRemote, deviceId, _time);
    await _applyRows(merged, {...sent, ...later});
    base.addAll(rows);
    state
      ..remove('pending')
      ..['round'] = reply['round']
      ..['time'] = _time
      ..['done'] = reply['id'];
    await _persist(peer, state);
  });

  Future<void> _applyRows(_Json rows, _Json existing) async {
    final tables = {
      for (final t in _tables)
        if (t != db.alarmMarks) t.actualTableName: t,
    };
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    var changed = false;
    for (final entry in rows.entries) {
      if (_equal(existing[entry.key], entry.value)) continue;
      final name = entry.key.split('/').first;
      final t = tables[name];
      final row = Map<String, dynamic>.of(entry.value as _Json);
      if (t == null ||
          entry.key != '$name/${row['id']}' ||
          row['id'] is! String ||
          (t == db.taskLists &&
              (row['system_key'] != null || row['id'] == _listId)) ||
          (t == db.changes && row['entity_type'] == 'alarm')) {
        throw const FormatException('不支持的同步记录');
      }
      final cols = t.$columns.map((c) => c.$name).toList();
      if (cols.length != row.length || !cols.every(row.containsKey)) {
        throw const FormatException('记录字段不匹配');
      }
      _translate(name, row, _inboxAlias, _listId);
      final updates = cols
          .where((c) => c != 'id')
          .map((c) => '"$c"=excluded."$c"')
          .join(',');
      final conflict = t == db.changes
          ? ''
          : ' ON CONFLICT(id) DO UPDATE SET $updates';
      await db.customStatement(
        'INSERT INTO "$name" (${_columns(t)}) VALUES (${List.filled(cols.length, '?').join(',')})$conflict',
        [for (final k in cols) row[k]],
      );
      changed = true;
    }
    if (changed) await _validateContents();
  }
}
