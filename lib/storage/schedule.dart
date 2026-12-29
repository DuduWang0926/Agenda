part of 'local_inbox.dart';

extension on Appointment {
  Block get block => Block(
    title,
    starts,
    ends,
    id: id,
    version: version,
    calendarId: calendarId,
    taskId: taskId,
    allDay: allDay,
    zone: zone,
    location: location,
    notes: notes,
    color: color,
  );
}

extension _Schedules on LocalInbox {
  Future<String> _calendar(PlannerCalendar c) async {
    if (c.name.trim().isEmpty) throw const FormatException('请填写日历名称');
    final id = c.id ?? newId();
    final old = await (db.select(
      db.planners,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if ((old?.version ?? 0) != c.version || old?.deleted == true) {
      throw StateError('日历已更新，请重新打开');
    }
    final time = _time;
    final row = Planner(
      id: id,
      name: c.name.trim(),
      color: c.color,
      visible: c.visible,
      createdUs: old?.createdUs ?? time,
      updatedUs: time,
      version: c.version + 1,
      modifiedBy: _deviceId,
      deleted: false,
    );
    await db.into(db.planners).insertOnConflictUpdate(row);
    await _log('calendar', old?.toJson(), row.toJson());
    return id;
  }

  Future<Appointment> _existing(Block e) async {
    final row = await (db.select(
      db.appointments,
    )..where((a) => a.id.equals(e.id!))).getSingleOrNull();
    if (row == null || row.deleted || row.version != e.version) {
      throw StateError('日程已变化，请重新打开');
    }
    return row;
  }

  Future<String> _schedule(
    Block e,
    bool sync, {
    bool generated = false,
    String? generatedId,
    Appointment? previous,
  }) async {
    e.validate();
    final old = previous ?? (e.id == null ? null : await _existing(e));
    if (!generated) {
      final snapshot = await _read(dashboard: true);
      final board = snapshot.board;
      final cal = board.calendars
          .where((c) => c.id == e.calendarId)
          .firstOrNull;
      if (cal == null) throw StateError('日历不可用');
      if (cal.version == 0) await _calendar(cal);
      if (e.taskId != null) {
        final task = snapshot.tasks[e.taskId];
        if (task == null ||
            (!board.isActive(task.node) && old?.taskId != task.id)) {
          throw StateError('关联任务不可用');
        }
        final first =
            old?.taskId != task.id &&
            await (db.select(db.appointments)
                      ..where((v) => v.taskId.equals(task.id))
                      ..limit(1))
                    .getSingleOrNull() ==
                null;
        if (board.isActive(task.node) &&
            (sync || first && task.planned == null)) {
          await _save(
            task,
            task.copyWith(planned: Value(e.firstDay(board.settings))),
          );
        }
      }
    }
    final time = _time;
    final row = Appointment(
      id: e.id ?? generatedId ?? newId(),
      createdUs: old?.createdUs ?? time,
      updatedUs: time,
      modifiedBy: _deviceId,
      version: (old?.version ?? 0) + 1,
      deleted: false,
      title: e.title.trim(),
      starts: e.start,
      ends: e.end,
      zone: e.resolvedZone,
      allDay: e.allDay,
      calendarId: e.calendarId,
      location: e.location,
      notes: e.notes,
      color: e.color,
      taskId: e.taskId,
    );
    if (old == null) {
      await db.into(db.appointments).insert(row);
    } else {
      await db.update(db.appointments).replace(row);
    }
    await _log('event', old?.toJson(), row.toJson());
    return row.id;
  }

  Future<void> _remove(Block e) async {
    final old = await _existing(e);
    final row = old.copyWith(
      deleted: true,
      updatedUs: _time,
      modifiedBy: _deviceId,
      version: old.version + 1,
    );
    await db.update(db.appointments).replace(row);
    await _log('event', old.toJson(), row.toJson());
  }
}
