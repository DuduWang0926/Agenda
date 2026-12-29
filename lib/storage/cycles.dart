part of 'local_inbox.dart';

extension _Cycles on LocalInbox {
  Future<List<Series>> _series() async => [
    for (final r in await db.select(db.cycles).get())
      if (!r.deleted) Series.from(r.id, jsonDecode(r.payload)),
  ];
  Future<void> _put(Series s) async {
    final old = await (db.select(
      db.cycles,
    )..where((r) => r.id.equals(s.id))).getSingleOrNull();
    final payload = jsonEncode(s);
    if (old?.payload == payload) return;
    final row = Cycle(
      id: s.id,
      payload: payload,
      version: (old?.version ?? 0) + 1,
      modifiedBy: _deviceId,
      createdUs: old?.createdUs ?? _time,
      updatedUs: _time,
      deleted: false,
    );
    await db.into(db.cycles).insertOnConflictUpdate(row);
    await _log('series', old?.toJson(), row.toJson());
  }

  Future<String> _today() async {
    final p = await db.select(db.preferences).getSingleOrNull();
    return calendarDay(DaySettings(zone: p?.zone ?? '').local(now()));
  }

  Future<void> _expand(String through) async {
    parseDay(through);
    final series = await _series();
    if (series.isEmpty) return;
    final today = await _today();
    final p = await db.select(db.preferences).getSingleOrNull();
    final window = [
      65,
      p?.startDays ?? 0,
      p?.endDays ?? 0,
      for (final saved in await _filters()) saved.horizon ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    final minimum = shiftDate(today, window);
    for (final s in series) {
      if (!s.subscription) {
        await _fill(s, through.compareTo(minimum) > 0 ? through : minimum);
      }
    }
  }

  Task _shift(Task t, int days) => t.copyWith(
    planned: Value(t.planned == null ? null : shiftDate(t.planned!, days)),
    due: Value(t.due == null ? null : shiftDate(t.due!, days)),
  );
  Future<void> _fill(Series s, String horizon, {bool replace = false}) async {
    if (s.rule.afterCompletion) {
      await _nextAfterCompletion(s);
      return;
    }
    final start = s.rule.start;
    if (horizon.compareTo(start) < 0) horizon = start;
    if (!s.task) {
      // A distant class can be moved into the current view before its original week.
      for (final entry in s.exceptions.entries) {
        if (entry.value != null &&
            entry.key.compareTo(horizon) > 0 &&
            decodeBlock(entry.value).start
                    .substring(0, 10)
                    .compareTo(horizon) <=
                0) {
          horizon = entry.key;
        }
      }
    }
    if (replace) {
      for (final d in s.members.keys) {
        if (d.compareTo(horizon) > 0) horizon = d;
      }
    }
    final dates = s.rule.dates(horizon).toSet();
    if (replace) {
      for (final k in s.members.keys.where((k) => !dates.contains(k))) {
        s.excluded.add(k);
      }
    }
    for (final date in dates) {
      if (s.hidden(date)) continue;
      final id = s.members[date];
      if (id != null && !replace) continue;
      if (s.task) {
        final k = s.anchor(date);
        final t = _shift(Task.fromJson(s.seeds[k]), daysBetween(k, date))
            .copyWith(
              id: _stableKey('occurrence', s.id, date),
              createdUs: _time,
              updatedUs: _time,
              version: 1,
              modifiedBy: _deviceId,
            );
        t.node.fields.validate();
        await db.into(db.tasks).insert(t);
        await _log('task', null, t.toJson());
        s.members[date] = t.id;
      } else {
        final e = s.exceptions[date] == null
            ? s.event(date)
            : decodeBlock(s.exceptions[date]);
        final old = id == null
            ? null
            : await (db.select(
                db.appointments,
              )..where((r) => r.id.equals(id))).getSingle();
        if (old != null &&
            !old.deleted &&
            jsonEncode(old.block.encode()) == jsonEncode(e.encode())) {
          continue;
        }
        s.members[date] = await _schedule(
          e.shifted(0, old: old?.block),
          false,
          generated: true,
          generatedId: _stableKey('occurrence', s.id, date),
          previous: old,
        );
      }
    }
    await _put(s);
  }

  // Original keys encode the sequence number, not the movable plan date.
  // Completing early or in another zone cannot create a second successor.
  Future<void> _completionChanged(String id, Transition action) async {
    for (final series in await _series()) {
      if (!series.rule.afterCompletion || !series.members.containsValue(id)) {
        continue;
      }
      final key = series.key(id);
      if (action == Transition.undo) {
        final next = shiftDate(key, 1);
        final child = series.members[next];
        if (child == null || series.excluded.contains(next)) return;
        final row = await (db.select(
          db.tasks,
        )..where((r) => r.id.equals(child))).getSingle();
        final b = (await _read(dashboard: true)).board;
        if (row.version != (series.generatedVersions[next] ?? 1) ||
            b.children.containsKey(child) ||
            b.linked(child).isNotEmpty ||
            b.attachments.any((a) => a.taskId == child) ||
            b.actual(child) != 0 ||
            b.countdowns.any((c) => c.taskId == child) ||
            b.requirements.containsKey(child) ||
            b.requirements.values.any((v) => v.contains(child))) {
          throw StateError('下一期已有修改或关联，无法自动撤回');
        }
        series.excluded.add(next);
        await _put(series);
      } else {
        await _nextAfterCompletion(series);
      }
    }
  }

  Future<void> _nextAfterCompletion(Series s) async {
    if (!s.task || s.stop != null) return;
    final keys = s.members.keys.where((k) => !s.excluded.contains(k)).toList()
      ..sort();
    if (keys.isEmpty || s.rule.count != null && keys.length >= s.rule.count!) {
      return;
    }
    final last = keys.last;
    final id = s.members[last]!;
    final previous = await (db.select(
      db.tasks,
    )..where((r) => r.id.equals(id))).getSingle();
    if (previous.completedUs == null || previous.deleted) return;
    final settings = await db.select(db.preferences).getSingleOrNull();
    final completed = DaySettings(zone: settings?.zone ?? '').local(
      DateTime.fromMicrosecondsSinceEpoch(previous.completedUs!, isUtc: true),
    );
    final plan = shiftDate(calendarDay(completed), s.rule.interval);
    if (s.rule.until != null && plan.compareTo(s.rule.until!) > 0) return;
    final key = shiftDate(last, 1);
    final seed = Task.fromJson(s.seeds[s.anchor(key)]);
    final task = _shift(seed, daysBetween(seed.planned ?? s.rule.start, plan))
        .copyWith(
          id: _stableKey('occurrence', s.id, key),
          planned: Value(plan),
          createdUs: _time,
          updatedUs: _time,
          modifiedBy: deviceId,
          version: 1,
        );
    task.node.fields.validate();
    if (s.members.containsKey(key)) {
      final existing = await (db.select(
        db.tasks,
      )..where((r) => r.id.equals(s.members[key]!))).getSingle();
      final changed = existing.applyFields(task.node.fields);
      await _save(existing, changed);
      s.generatedVersions[key] =
          existing.version + (existing == changed ? 0 : 1);
      s.excluded.remove(key);
    } else {
      await db.into(db.tasks).insert(task);
      await _log('task', null, task.toJson());
      s.members[key] = task.id;
      s.generatedVersions[key] = task.version;
    }
    await _put(s);
  }

  Future<void> _repeat(String id, Rule rule) async {
    final b = await _read(dashboard: true);
    if (b.board.membership.containsKey(id)) throw StateError('已经属于系列');
    final t = b.tasks[id], e = b.blocks[id];
    if (rule.afterCompletion && t == null) {
      throw const FormatException('仅任务支持完成后重复');
    }
    if ((t?.planned ?? e?.start.substring(0, 10)) != rule.start ||
        rule.dates(rule.start).isEmpty) {
      throw const FormatException('首期日期必须符合所选星期和单双周');
    }
    if (t != null && !b.board.isActive(t.node)) throw StateError('请选择活动任务');
    final s = Series(
      newId(),
      rule,
      members: {rule.start: id},
      seeds: {rule.start: t?.toJson() ?? e!.encode()},
    );
    await _put(s);
    await _expand(shiftDate(rule.start, 65));
  }

  Future<void> _reviseRule(String id, Rule rule) async {
    final s = (await _series()).singleWhere((s) => s.id == id);
    if (s.rule.afterCompletion != rule.afterCompletion) {
      throw const FormatException('固定日期和完成后重复之间不能直接切换');
    }
    if (s.feed ||
        s.stop != null ||
        s.rule.start != rule.start ||
        rule.dates(rule.start).isEmpty) {
      throw const FormatException('请保留首期并检查星期与单双周');
    }
    if (rule.afterCompletion) {
      s.rule = rule;
      await _put(s);
      await _nextAfterCompletion(s);
      return;
    }
    final horizon = ([
      shiftDate(await _today(), 65),
      ...s.members.keys,
    ]..sort()).last;
    final valid = rule.dates(horizon).toSet();
    final tasks = s.task ? (await _read()).tasks : <String, Task>{};
    s.rule = rule;
    s.excluded.clear();
    for (final entry in s.members.entries) {
      if (valid.contains(entry.key) || s.exceptions.containsKey(entry.key)) {
        continue;
      }
      if (s.task && tasks[entry.value]!.node.stage != Stage.active) continue;
      s.excluded.add(entry.key);
    }
    await _fill(s, horizon);
  }

  Future<void> _control(String id, String action, String? member) async {
    final s = (await _series()).singleWhere((s) => s.id == id);
    if (s.feed) throw StateError('订阅只读');
    if (s.stop != null && !s.paused) throw StateError('系列已结束');
    final cutoff = shiftDate(await _today(), 1);
    switch (action) {
      case '跳过本次':
        if (s.rule.afterCompletion) throw const FormatException('完成后重复不支持跳过');
        s.exceptions[s.key(member!)] = null;
      case '暂停':
        s.paused = true;
        s.stop = cutoff;
      case '恢复':
        if (!s.paused) throw StateError('系列已结束');
        s.paused = false;
        s.stop = null;
      case '结束':
        s.paused = false;
        s.stop = cutoff;
      default:
        throw StateError('未知操作');
    }
    await _put(s);
    if (action == '恢复') await _expand(shiftDate(cutoff, 65));
  }

  Future<void> _editTask(Task old, TaskFields fields, Scope scope) async {
    final changed = old.applyFields(fields);
    final s = (await _series())
        .where((s) => s.members.containsValue(old.id))
        .firstOrNull;
    if (s == null) {
      await _save(old, changed);
      return;
    }
    final key = s.key(old.id);
    if (scope == Scope.once) {
      s.exceptions[key] = true;
      await _save(old, changed);
    } else {
      final from = scope == Scope.all ? s.rule.start : key;
      s.seeds.removeWhere((k, _) => k.compareTo(from) >= 0);
      s.seeds[from] = _shift(changed, daysBetween(key, from)).toJson();
      s.exceptions.remove(key);
      final tasks = (await _read()).tasks;
      for (final entry in s.members.entries) {
        final d = entry.key, t = tasks[entry.value]!;
        if (d.compareTo(from) < 0 ||
            s.exceptions.containsKey(d) ||
            t.node.stage != Stage.active) {
          continue;
        }
        final f = _shift(changed, daysBetween(key, d)).node.fields;
        f.validate();
        await _save(t, t.applyFields(f));
      }
    }
    await _put(s);
  }

  Future<String> _changeEvent(
    Block e,
    bool sync,
    Scope scope,
    bool remove,
  ) async {
    if (e.id == null) return _schedule(e, sync);
    final s = (await _series())
        .where((s) => s.members.containsValue(e.id))
        .firstOrNull;
    if (s?.feed == true) throw StateError('订阅日程只读');
    await _existing(e);
    if (s == null) {
      if (!remove) return _schedule(e, sync);
      await _remove(e);
      return e.id!;
    }
    final key = s.key(e.id!);
    if (scope == Scope.once) {
      if (remove) {
        await _remove(e);
        s.exceptions[key] = null;
      } else {
        await _schedule(e, sync);
        s.exceptions[key] = e.encode();
      }
    } else {
      final from = scope == Scope.all ? s.rule.start : key;
      if (remove) {
        s.stop = from;
        s.paused = false;
      } else {
        await _schedule(e, sync);
        s.seeds.removeWhere((k, _) => k.compareTo(from) >= 0);
        s.seeds[from] = e.shifted(daysBetween(key, from)).encode();
        s.exceptions.remove(key);
        for (final entry in s.members.entries) {
          final d = entry.key;
          if (d == key ||
              d.compareTo(from) < 0 ||
              s.exceptions.containsKey(d)) {
            continue;
          }
          final old = await (db.select(
            db.appointments,
          )..where((r) => r.id.equals(entry.value))).getSingle();
          if (!old.deleted) {
            await _schedule(
              s.event(d).shifted(0, old: old.block),
              false,
              generated: true,
              previous: old,
            );
          }
        }
      }
    }
    await _put(s);
    return e.id!;
  }

  Future<void> _ensureCalendar(String calendar) async {
    final c = (await _read(dashboard: true)).calendars
        .singleWhere((c) => c.id == calendar);
    if (c.version == 0) await _calendar(c);
  }

  Future<String> _subscribe(String url, String calendar) async {
    final uri = Uri.parse(url);
    if (!['https', 'http'].contains(uri.scheme) || uri.host.isEmpty) {
      throw const FormatException('请填写 HTTP 或 HTTPS 地址');
    }
    await _ensureCalendar(calendar);
    if ((await _series()).any((s) => s.subscription && s.source == url)) {
      throw StateError('已订阅该地址');
    }
    final s = Series(
      newId(),
      Rule(await _today()),
      feed: true,
      source: url,
      seeds: {'calendar': calendar},
    );
    await _put(s);
    return s.id;
  }

  Future<void> _import(
    List<Series> items,
    String source,
    String calendar,
    bool update,
    String? feedId,
  ) async {
    await _ensureCalendar(calendar);
    final existing = await _series();
    final feed = feedId == null
        ? null
        : existing.singleWhere(
            (s) =>
                s.id == feedId &&
                s.subscription &&
                s.source == source &&
                s.seeds['calendar'] == calendar,
          );
    final index = {
      for (final s in existing)
        if (!s.subscription && s.source == source && s.feed == (feed != null))
          s.uid: s,
    };
    final horizon = shiftDate(await _today(), 65);
    for (final item in items) {
      final old = index.remove(item.uid);
      if (old != null && !update) continue;
      final s = Series(
        old?.id ?? newId(),
        item.rule,
        source: source,
        uid: item.uid,
        feed: feed != null,
        members: old?.members,
        stop: item.stop,
      );
      // A standalone event keeps its local ID when a new file moves DTSTART.
      if (old != null &&
          old.rule.count == 1 &&
          item.rule.count == 1 &&
          old.rule.start != item.rule.start) {
        final prior = s.members.remove(old.rule.start);
        if (prior != null) s.members[item.rule.start] = prior;
      }
      for (final pair in item.seeds.entries) {
        s.seeds[pair.key] = decodeBlock(pair.value)
            .shifted(0, calendar: calendar)
            .encode();
      }
      for (final pair in item.exceptions.entries) {
        s.exceptions[pair.key] = pair.value == null
            ? null
            : decodeBlock(pair.value).shifted(0, calendar: calendar).encode();
      }
      final end = shiftDate(s.rule.start, 65);
      await _fill(s, end.compareTo(horizon) > 0 ? end : horizon, replace: true);
    }
    if (feed != null) {
      for (final s in index.values) {
        s.stop = s.rule.start;
        await _put(s);
      }
      feed.success = now().toUtc().toIso8601String();
      await _put(feed);
    }
  }
}
