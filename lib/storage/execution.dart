part of 'local_inbox.dart';

extension _Operations on LocalInbox {
  Future<Map<String, Set<String>>> _requirements() async {
    final result = <String, Set<String>>{};
    for (final e in await db.select(db.taskEdges).get()) {
      if (!e.deleted) (result[e.target] ??= {}).add(e.prerequisite);
    }
    return result;
  }

  Future<void> _edge(String target, String pre, bool enabled) async {
    final snapshot = await _read();
    final edges = await _requirements();
    final old =
        await (db.select(db.taskEdges)..where(
              (t) => t.target.equals(target) & t.prerequisite.equals(pre),
            ))
            .getSingleOrNull();
    if (enabled == (old != null && !old.deleted)) return;
    if (enabled) {
      (edges[target] ??= {}).add(pre);
      Board(
        snapshot.board.lists.values,
        snapshot.board.nodes.values,
        requirements: edges,
      ).validateGraph();
    }
    final entry = TaskEdge(
      id: old?.id ?? _stableKey('edge', target, pre),
      target: target,
      prerequisite: pre,
      createdUs: old?.createdUs ?? _time,
      updatedUs: _time,
      version: (old?.version ?? 0) + 1,
      modifiedBy: _deviceId,
      deleted: !enabled,
    );
    await db.into(db.taskEdges).insertOnConflictUpdate(entry);
    await _log('dependency', old?.toJson(), entry.toJson());
  }

  Future<void> _work(String id, int minutes, DateTime at) async {
    if (minutes <= 0 || minutes > 1440 || at.isAfter(now())) {
      throw const FormatException('请填写 1–1440 分钟，不能记录未来的投入');
    }
    final t = (await _read()).tasks[id];
    if (t == null || t.deleted) throw StateError('任务不可用');
    final e = WorkLog(
      id: newId(),
      taskId: id,
      projectId: t.listId,
      minutes: minutes,
      occurredUs: at.microsecondsSinceEpoch,
      createdUs: _time,
      updatedUs: _time,
      modifiedBy: _deviceId,
      version: 1,
      deleted: false,
    );
    await db.into(db.workLogs).insert(e);
    await _log('work', null, e.toJson());
  }

  Future<void> _removeEffort(String id) async {
    final old = await (db.select(
      db.workLogs,
    )..where((t) => t.id.equals(id))).getSingle();
    if (old.deleted) return;
    final e = old.copyWith(
      deleted: true,
      version: old.version + 1,
      updatedUs: _time,
      modifiedBy: _deviceId,
    );
    await db.update(db.workLogs).replace(e);
    await _log('work', old.toJson(), e.toJson());
  }

  Future<Routine> _routine() async {
    final row = await db.select(db.routines).getSingleOrNull();
    if (row == null || row.deleted) return const Routine();
    return Routine.from(jsonDecode(row.payload));
  }

  Future<void> _setRoutine(Routine value) async {
    value.validate();
    final old = await db.select(db.routines).getSingleOrNull();
    final e = RoutineRow(
      id: 'routine',
      payload: jsonEncode(value),
      createdUs: old?.createdUs ?? _time,
      updatedUs: _time,
      version: (old?.version ?? 0) + 1,
      modifiedBy: _deviceId,
      deleted: false,
    );
    if (e.payload == old?.payload) return;
    await db.into(db.routines).insertOnConflictUpdate(e);
    await _log('routine', old?.toJson(), e.toJson());
    // Closing an alert category must also retire deferred deliveries.
    for (final mark in await (db.select(
      db.alarmMarks,
    )..where((m) => m.snoozeUs.isNotNull())).get()) {
      if (!value.enabled ||
          value.disabled.contains(mark.id.split(':').first) ||
          value.overrides[mark.id] == -1) {
        final next = mark.copyWith(
          version: mark.version + 1,
          updatedUs: _time,
          modifiedBy: _deviceId,
          snoozeUs: const Value(null),
        );
        await db.update(db.alarmMarks).replace(next);
        await _log('alarm', mark.toJson(), next.toJson());
      }
    }
  }

  Future<void> _mark(AlertItem item, int? snooze) async {
    final old = await (db.select(
      db.alarmMarks,
    )..where((t) => t.id.equals(item.id))).getSingleOrNull();
    final e = AlarmMark(
      id: item.id,
      fingerprint: item.fingerprint,
      snoozeUs: snooze,
      createdUs: old?.createdUs ?? _time,
      updatedUs: _time,
      version: (old?.version ?? 0) + 1,
      modifiedBy: _deviceId,
      deleted: false,
    );
    if (old == null) {
      await db.into(db.alarmMarks).insert(e);
    } else {
      await db.update(db.alarmMarks).replace(e);
    }
    await _log('alarm', old?.toJson(), e.toJson());
  }

  Future<List<AlertItem>> _claim() async {
    final b = (await _read(dashboard: true)).board;
    final instant = now();
    final due = DayView(
      b,
      instant,
    ).alerts.where((item) => item.ready(instant)).toList();
    for (final item in due) {
      await _mark(item, null);
    }
    return due;
  }

  Future<void> _snooze(AlertItem item, int minutes) async {
    if (minutes < 1 || minutes > 1440) throw const FormatException('稍后提醒时间无效');
    final b = (await _read(dashboard: true)).board;
    final mark = b.marks[item.id];
    if (mark?.fingerprint != item.fingerprint || mark?.snoozeUs != null) {
      throw StateError('提醒已变化');
    }
    b.marks.remove(item.id);
    if (!DayView(
      b,
      now(),
    ).alerts.any((e) => e.id == item.id && e.fingerprint == item.fingerprint)) {
      throw StateError('原提醒已失效');
    }
    await _mark(
      item,
      now().add(Duration(minutes: minutes)).microsecondsSinceEpoch,
    );
  }

  Future<Review> _review(String start, int length) async {
    parseDay(start);
    final b = (await _read(dashboard: true)).board;
    final end = wallTime(shiftDate(start, length), '00:00', b.settings);
    if (end.isAfter(now())) return Review(b, start, length);
    // Undo changes after the selected period in memory, including deletes and moves.
    final cutoff = end.microsecondsSinceEpoch;
    final changes =
        await (db.select(db.changes)
              ..where(
                (c) =>
                    c.occurredUs.isBiggerOrEqualValue(cutoff) &
                    c.entityType.isIn(['task', 'event', 'series', 'taskList']),
              )
              ..orderBy([(c) => OrderingTerm.desc(c.version)]))
            .get();
    final previous = <String, Map<String, dynamic>>{};
    for (final change in changes) {
      if (change.beforeJson != null) {
        (previous[change.entityId] ??= {}).addAll(
          jsonDecode(change.beforeJson!),
        );
      }
    }
    final tasks = [
      for (final t in await db.select(db.tasks).get())
        if (t.createdUs < cutoff)
          Task.fromJson(t.toJson()..addAll(previous[t.id] ?? {})).node,
    ];
    final lists = [
      for (final l in await db.select(db.taskLists).get())
        if (l.createdUs < cutoff)
          TaskList.fromJson(l.toJson()..addAll(previous[l.id] ?? {})),
    ];
    final series = [
      for (final s in await db.select(db.cycles).get())
        if (s.createdUs < cutoff)
          Series.from(
            s.id,
            jsonDecode(previous[s.id]?['payload'] ?? s.payload),
          ),
    ];
    final events = [
      for (final e in await db.select(db.appointments).get())
        if (e.createdUs < cutoff)
          Appointment.fromJson(e.toJson()..addAll(previous[e.id] ?? {})),
    ];
    final past = Board(
      [
        for (final l in lists)
          Project(l.id, l.name, archived: l.archivedUs != null),
      ],
      tasks,
      series: series,
      settings: b.settings,
      efforts: b.efforts.where((e) => e.at.isBefore(end)).toList(),
      blocks: {},
    );
    for (final e in events) {
      if (!e.deleted && !past.hidden.contains(e.id)) {
        past.blocks[e.id] = e.block;
      }
    }
    return Review(past, start, length);
  }
}
