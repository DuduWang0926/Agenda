import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';

import 'package:drift/drift.dart';

import '../domain/inbox.dart';
import '../domain/tasks.dart';
import 'database.dart';
part 'schedule.dart';
part 'backup.dart';
part 'cycles.dart';
part 'execution.dart';
part 'sync.dart';
part 'advanced.dart';

extension on Task {
  TaskNode get node => TaskNode(
    id: id,
    listId: listId,
    parentId: parentId,
    position: position,
    createdUs: createdUs,
    version: version,
    stage: deleted
        ? Stage.trash
        : completedUs != null
        ? Stage.done
        : archivedUs != null
        ? Stage.archived
        : Stage.active,
    stateUs: deleted ? deletedUs : completedUs ?? archivedUs,
    fields: TaskFields(
      title,
      planned: planned,
      due: due,
      dueTime: dueTime,
      zone: zone,
      priority: priority,
      important: important,
      tags: tags,
      notes: notes,
      links: links,
      minutes: minutes,
    ),
  );

  Task applyFields(TaskFields f) => copyWith(
    title: TaskTitle(f.title).value,
    planned: Value(f.planned),
    due: Value(f.due),
    dueTime: Value(f.dueTime),
    zone: Value(f.dueTime == null ? null : f.zone),
    priority: f.priority,
    important: f.important,
    tags: f.tags,
    notes: f.notes,
    links: f.links,
    minutes: Value(f.minutes),
  );
}

class _Snapshot {
  _Snapshot(
    this.lists,
    this.tasks, {
    this.settings = const DaySettings(),
    this.events = const [],
    this.calendars = const [PlannerCalendar.personal],
    this.blocks = const {},
    this.series = const [],
    this.routine = const Routine(),
    this.requirements = const {},
    this.efforts = const [],
    this.marks = const {},
    this.filters = const [],
    this.attachments = const [],
  });
  final List<TaskFilter> filters;
  final List<AttachmentInfo> attachments;
  final Routine routine;
  final Map<String, Set<String>> requirements;
  final List<Effort> efforts;
  final Map<String, Mark> marks;
  final List<Series> series;
  final DaySettings settings;
  final List<Countdown> events;
  final List<PlannerCalendar> calendars;
  final Map<String, Block> blocks;
  final List<TaskList> lists;
  final Map<String, Task> tasks;
  late final board = Board(
    lists
        .where((l) => !l.deleted)
        .map(
          (l) => Project(
            l.id,
            l.systemKey == 'inbox' ? '总任务' : l.name,
            inbox: l.systemKey == 'inbox',
            archived: l.archivedUs != null,
            position: l.position,
          ),
        ),
    tasks.values.map((t) => t.node),
    settings: settings,
    series: series,
    routine: routine,
    requirements: requirements,
    efforts: efforts,
    marks: marks,
    filters: filters,
    attachments: attachments,
    countdowns: events,
    blocks: blocks,
    calendars: calendars,
  );

  int firstPosition(String listId, String? parentId) {
    var first = 0;
    for (final t in tasks.values) {
      if ((parentId == null || t.listId == listId) &&
          t.parentId == parentId &&
          t.position < first) {
        first = t.position;
      }
    }
    return first - 1;
  }

  void checkDestination(String listId, String? parentId) {
    if (board.lists[listId]?.archived != false) throw StateError('列表不可用');
    final parent = board.nodes[parentId];
    if (parentId != null &&
        (parent == null ||
            !board.isActive(parent) ||
            parent.listId != listId)) {
      throw StateError('父任务已移动或不可用');
    }
  }
}

class LocalInbox implements TaskStore {
  @override
  Future<void> require(String target, String prerequisite, bool enabled) =>
      db.transaction(() => _edge(target, prerequisite, enabled));
  @override
  Future<void> logMinutes(String task, int minutes, DateTime at) =>
      db.transaction(() => _work(task, minutes, at));
  @override
  Future<void> removeEffort(String id) =>
      db.transaction(() => _removeEffort(id));
  @override
  Future<void> setRoutine(Routine value) =>
      db.transaction(() => _setRoutine(value));
  @override
  Future<List<AlertItem>> claimAlerts() => db.transaction(_claim);
  @override
  Future<void> snooze(AlertItem item, int minutes) =>
      db.transaction(() => _snooze(item, minutes));
  @override
  Future<Review> review(String start, int length) =>
      db.transaction(() => _review(start, length));

  @override
  Future<void> reviseRule(String series, Rule rule) =>
      db.transaction(() => _reviseRule(series, rule));
  @override
  Future<void> repeat(String id, Rule rule) =>
      db.transaction(() => _repeat(id, rule));
  @override
  Future<void> expand(String through) => db.transaction(() => _expand(through));
  @override
  Future<void> control(String series, String action, {String? member}) =>
      db.transaction(() => _control(series, action, member));
  @override
  Future<void> importSeries(
    List<Series> items,
    String source,
    String calendar, {
    bool update = false,
    String? feedId,
  }) => db.transaction(() => _import(items, source, calendar, update, feedId));
  @override
  Future<String> subscribe(String url, String calendar) =>
      db.transaction(() => _subscribe(url, calendar));
  LocalInbox(this.db, {required this.now, required this.newId});
  final AgendaDatabase db;
  final Clock now;
  final IdGenerator newId;
  late String _deviceId;
  late String _listId;
  int get _time => now().microsecondsSinceEpoch;

  @override
  Future<String> saveCalendar(PlannerCalendar calendar) =>
      db.transaction(() => _calendar(calendar));
  @override
  Future<String> saveBlock(
    Block block, {
    bool syncPlan = false,
    Scope scope = Scope.once,
  }) => db.transaction(() => _changeEvent(block, syncPlan, scope, false));
  @override
  Future<void> removeBlock(Block block, {Scope scope = Scope.once}) =>
      db.transaction(() async {
        await _changeEvent(block, false, scope, true);
      });
  @override
  Future<String> backup() => db.transaction(_export);
  @override
  Future<Map<String, int>> preview(String data) => _check(data);
  @override
  Future<void> restore(String data) async {
    await _check(data);
    final inbox = await db.transaction(() async {
      final id = await _replace(_decode(data));
      await db.customStatement('DELETE FROM sync_peers');
      await db.customStatement('DELETE FROM lan_identity');
      return id;
    });
    _listId = inbox;
  }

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
      final existing = await (db.select(
        db.taskLists,
      )..where((l) => l.systemKey.equals('inbox'))).getSingleOrNull();
      if (existing != null) return (deviceId, existing.id);
      final list = await _insertList('总任务', deviceId, 0, systemKey: 'inbox');
      return (deviceId, list.id);
    });
    _deviceId = ids.$1;
    _listId = ids.$2;
    await expand(shiftDate(calendarDay(now()), 65));
  }

  Future<_Snapshot> _read({bool dashboard = false}) async {
    final lists = await (db.select(
      db.taskLists,
    )..orderBy([(l) => OrderingTerm.asc(l.position)])).get();
    final tasks = await db.select(db.tasks).get();
    final map = {for (final t in tasks) t.id: t};
    if (!dashboard) return _Snapshot(lists, map);
    final p = await db.select(db.preferences).getSingleOrNull();
    final events = await db.select(db.milestones).get();
    final planners = await db.select(db.planners).get();
    final appointments = await db.select(db.appointments).get();
    final series = await _series();
    final hidden = {
      for (final s in series)
        for (final e in s.members.entries)
          if (s.hidden(e.key)) e.value,
    };
    return _Snapshot(
      lists,
      series: series,
      filters: await _filters(),
      attachments: await _attachments(),
      routine: await _routine(),
      requirements: await _requirements(),
      efforts: [
        for (final e in await db.select(db.workLogs).get())
          if (!e.deleted)
            (
              id: e.id,
              task: e.taskId,
              project: e.projectId,
              minutes: e.minutes,
              at: DateTime.fromMicrosecondsSinceEpoch(
                e.occurredUs,
                isUtc: true,
              ),
            ),
      ],
      marks: {
        for (final m in await db.select(db.alarmMarks).get())
          if (!m.deleted)
            m.id: (fingerprint: m.fingerprint, snoozeUs: m.snoozeUs),
      },
      calendars: [
        if (!planners.any((c) => c.id == 'personal')) PlannerCalendar.personal,
        for (final c in planners)
          if (!c.deleted)
            PlannerCalendar(
              c.name,
              c.color,
              id: c.id,
              version: c.version,
              visible: c.visible,
            ),
      ],
      blocks: {
        for (final e in appointments)
          if (!e.deleted && !hidden.contains(e.id)) e.id: e.block,
      },
      map,
      settings: p == null || p.deleted
          ? const DaySettings()
          : DaySettings(
              start: p.startDays,
              scale: p.scale,
              showDue: p.showDue,
              weighted: p.weighted,
              end: p.endDays,
              weekStart: p.weekStart,
              zone: p.zone,
            ),
      events: [
        for (final e in events)
          if (!e.deleted)
            Countdown(
              e.name,
              id: e.id,
              version: e.version,
              target: e.target,
              taskId: e.taskId,
              eventId: e.eventId,
              color: e.color,
              notes: e.notes,
              pinned: e.pinned,
              annual: e.annual,
              archived: e.archivedUs != null,
            ),
      ],
    );
  }

  @override
  Stream<Board> watchBoard() => db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.savedFilters,
          db.taskFiles,
          db.cycles,
          db.alarmMarks,
          db.routines,
          db.taskEdges,
          db.workLogs,
          db.planners,
          db.appointments,
          db.taskLists,
          db.tasks,
          db.preferences,
          db.milestones,
        },
      )
      .watch()
      .asyncMap(
        (_) => db.transaction(() async => (await _read(dashboard: true)).board),
      );

  @override
  Stream<List<InboxTask>> watchTasks() => watchBoard().map(
    (board) => [
      for (final row in board.rows(listId: _listId))
        InboxTask(
          id: row.node.id,
          listId: _listId,
          title: row.node.fields.title,
          createdAt: DateTime.fromMicrosecondsSinceEpoch(
            row.node.createdUs,
            isUtc: true,
          ),
        ),
    ],
  );

  // Sync metadata lives in the log envelope. JSON carries just the changed fields.
  Future<void> _log(
    String type,
    Map<String, dynamic>? before,
    Map<String, dynamic> after,
  ) async {
    const meta = {'id', 'createdUs', 'updatedUs', 'modifiedBy', 'version'};
    final keys = after.keys.where(
      (k) => !meta.contains(k) && (before == null || before[k] != after[k]),
    );
    await db
        .into(db.changes)
        .insert(
          ChangesCompanion.insert(
            id: newId(),
            entityType: type,
            entityId: after['id'],
            deviceId: after['modifiedBy'],
            occurredUs: after['updatedUs'],
            version: after['version'],
            baseVersion: Value(before?['version']),
            beforeJson: Value(
              before == null
                  ? null
                  : jsonEncode({for (final k in keys) k: before[k]}),
            ),
            afterJson: jsonEncode({for (final k in keys) k: after[k]}),
          ),
        );
  }

  @override
  Future<void> configure(DaySettings settings) => db.transaction(() async {
    settings.validate();
    final before = await db.select(db.preferences).getSingleOrNull();
    final time = _time;
    final next = Preference(
      id: 'day',
      createdUs: before?.createdUs ?? time,
      updatedUs: time,
      modifiedBy: _deviceId,
      version: (before?.version ?? 0) + 1,
      deleted: false,
      startDays: settings.start,
      scale: settings.scale,
      showDue: settings.showDue,
      weighted: settings.weighted,
      endDays: settings.end,
      weekStart: settings.weekStart,
      zone: settings.zone,
    );
    await db.into(db.preferences).insertOnConflictUpdate(next);
    await _log('settings', before?.toJson(), next.toJson());
    await _expand(calendarDay(settings.local(now())));
  });

  @override
  Future<void> saveCountdown(Countdown item) => db.transaction(() async {
    if (item.name.trim().isEmpty) throw const FormatException('请填写名称');
    final before = item.id == null
        ? null
        : await (db.select(
            db.milestones,
          )..where((m) => m.id.equals(item.id!))).getSingleOrNull();
    if (item.id != null &&
        (before == null || before.deleted || before.version != item.version)) {
      throw StateError('倒数日已更新，请重新打开');
    }
    if (item.eventId != null) {
      if (item.taskId != null) throw const FormatException('只能选择一个来源');
      if (before?.eventId != item.eventId) {
        final source = await (db.select(
          db.appointments,
        )..where((e) => e.id.equals(item.eventId!))).getSingleOrNull();
        if (source == null || source.deleted) throw StateError('日程已删除');
      }
    } else if (item.taskId == null) {
      parseDay(item.target ?? '');
    } else if (before?.taskId != item.taskId) {
      final task = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(item.taskId!))).getSingleOrNull();
      if (task == null || task.deleted || task.due == null) {
        throw StateError('请选择有截止日期的任务');
      }
    }
    final time = _time;
    final next = Milestone(
      id: item.id ?? newId(),
      createdUs: before?.createdUs ?? time,
      updatedUs: time,
      modifiedBy: _deviceId,
      version: item.version + 1,
      deleted: false,
      name: item.name.trim(),
      target: item.taskId == null && item.eventId == null ? item.target : null,
      eventId: item.eventId,
      taskId: item.taskId,
      notes: item.notes,
      color: item.color,
      pinned: item.pinned,
      annual: item.annual,
      archivedUs: item.archived ? (before?.archivedUs ?? time) : null,
    );
    if (before == null) {
      await db.into(db.milestones).insert(next);
    } else {
      await db.update(db.milestones).replace(next);
    }
    await _log('countdown', before?.toJson(), next.toJson());
  });

  Future<void> _save(Task before, Task changed) async {
    if (before == changed) return;
    final next = changed.copyWith(
      version: before.version + 1,
      updatedUs: _time,
      modifiedBy: _deviceId,
    );
    await db.update(db.tasks).replace(next);
    await _log('task', before.toJson(), next.toJson());
  }

  Future<void> _saveList(TaskList before, TaskList changed) async {
    if (before == changed) return;
    final next = changed.copyWith(
      version: before.version + 1,
      updatedUs: _time,
      modifiedBy: _deviceId,
    );
    await db.update(db.taskLists).replace(next);
    await _log('taskList', before.toJson(), next.toJson());
  }

  Future<TaskList> _insertList(
    String name,
    String device,
    int position, {
    String? systemKey,
  }) async {
    final time = _time;
    final list = TaskList(
      id: newId(),
      createdUs: time,
      updatedUs: time,
      version: 1,
      modifiedBy: device,
      deleted: false,
      systemKey: systemKey,
      name: name,
      position: position,
    );
    await db.into(db.taskLists).insert(list);
    await _log('taskList', null, list.toJson());
    return list;
  }

  @override
  Future<String> createList(String name) => db.transaction(() async {
    final lists = (await _read()).lists;
    final result = await _insertList(
      TaskTitle(name).value,
      _deviceId,
      lists.last.position + 1,
    );
    return result.id;
  });

  Future<TaskList> _ordinary(String id) async {
    final list = await (db.select(
      db.taskLists,
    )..where((l) => l.id.equals(id))).getSingle();
    if (list.systemKey != null || list.deleted) throw StateError('系统列表不能修改');
    return list;
  }

  @override
  Future<void> renameList(String id, String name) => db.transaction(() async {
    final list = await _ordinary(id);
    await _saveList(list, list.copyWith(name: TaskTitle(name).value));
  });

  @override
  Future<void> manageList(
    String id,
    ProjectAction action,
  ) => db.transaction(() async {
    final list = await _ordinary(id);
    if (action == ProjectAction.archive || action == ProjectAction.restore) {
      await _saveList(
        list,
        list.copyWith(
          archivedUs: Value(action == ProjectAction.archive ? _time : null),
        ),
      );
      return;
    }
    final lists = (await _read()).lists
        .where((l) => l.systemKey == null && l.archivedUs == null && !l.deleted)
        .toList();
    final i = lists.indexOf(list);
    final j = i + (action == ProjectAction.up ? -1 : 1);
    if (i < 0 || j < 0 || j >= lists.length) return;
    final other = lists[j];
    await _saveList(list, list.copyWith(position: other.position));
    await _saveList(other, other.copyWith(position: list.position));
  });

  @override
  Future<void> add(TaskTitle title) async {
    await createTask(TaskFields(title.value));
  }

  @override
  Future<String> createTask(
    TaskFields fields, {
    String? listId,
    String? parentId,
  }) => db.transaction(() async {
    fields.validate();
    final snapshot = await _read();
    final dest = listId ?? snapshot.tasks[parentId]?.listId ?? _listId;
    snapshot.checkDestination(dest, parentId);
    final time = _time;
    final task = Task(
      id: newId(),
      createdUs: time,
      updatedUs: time,
      version: 1,
      modifiedBy: _deviceId,
      deleted: false,
      listId: dest,
      parentId: parentId,
      title: fields.title,
      position: snapshot.firstPosition(dest, parentId),
      priority: 0,
      important: false,
      tags: '',
      notes: '',
      links: '',
    ).applyFields(fields);
    await db.into(db.tasks).insert(task);
    await _log('task', null, task.toJson());
    return task.id;
  });

  @override
  Future<void> edit(
    TaskNode node,
    TaskFields fields, {
    Scope scope = Scope.once,
  }) => db.transaction(() async {
    fields.validate();
    final snapshot = await _read();
    final task = snapshot.tasks[node.id]!;
    if (task.version != node.version || !snapshot.board.isActive(task.node)) {
      throw StateError('任务已变更，请重新打开后编辑');
    }
    await _editTask(task, fields, scope);
  });

  @override
  Future<void> move(String id, String listId, String? parentId) =>
      db.transaction(() async {
        final snapshot = await _read();
        final branch = snapshot.board.moveSet(id, listId, parentId);
        if (branch.first.listId == listId &&
            branch.first.parentId == parentId) {
          return;
        }
        final position = snapshot.firstPosition(listId, parentId);
        for (final node in branch) {
          final old = snapshot.tasks[node.id]!;
          await _save(
            old,
            old.copyWith(
              listId: listId,
              parentId: node.id == id ? Value(parentId) : const Value.absent(),
              position: node.id == id ? position : old.position,
            ),
          );
        }
      });

  // Share root order across lists without changing ownership.
  @override
  Future<void> placeTask(String id, String target, {required bool after}) =>
      db.transaction(() async {
        if (id == target) return;
        final snapshot = await _read();
        final rows = snapshot.board.rows();
        final source = rows.where((r) => r.node.id == id).firstOrNull;
        if (source == null) throw StateError('任务已变更，请重新排序');
        final peers = [
          for (final r in rows)
            if (source.depth == 0
                ? r.depth == 0
                : r.node.parentId == source.node.parentId)
              r.node.id,
        ];
        if (!peers.contains(target)) throw StateError('请在同一层级内排序');
        final first = snapshot.tasks[peers.first]!.position;
        peers.remove(id);
        peers.insert(peers.indexOf(target) + (after ? 1 : 0), id);
        for (var i = 0; i < peers.length; i++) {
          final task = snapshot.tasks[peers[i]]!;
          if (task.position != first + i) {
            await _save(task, task.copyWith(position: first + i));
          }
        }
      });

  @override
  Future<void> reorder(String id, int direction) => db.transaction(() async {
    final snapshot = await _read();
    final task = snapshot.tasks[id]!;
    final siblings =
        snapshot.tasks.values
            .where(
              (t) =>
                  t.listId == task.listId &&
                  t.parentId == task.parentId &&
                  snapshot.board.isActive(t.node),
            )
            .toList()
          ..sort((a, b) => a.position.compareTo(b.position));
    final i = siblings.indexOf(task);
    final j = i + direction;
    if (i < 0 || j < 0 || j >= siblings.length) return;
    final other = siblings[j];
    await _save(task, task.copyWith(position: other.position));
    await _save(other, other.copyWith(position: task.position));
  });

  @override
  Future<void> changeState(
    String id,
    Transition action, {
    bool includeChildren = false,
    String? newPlan,
    bool clearPlan = false,
    bool cancelFuture = false,
  }) => db.transaction(() async {
    final snapshot = await _read();
    final board = snapshot.board;
    final schedule =
        cancelFuture &&
            (action == Transition.archive || action == Transition.complete)
        ? (await _read(dashboard: true)).board
        : null;
    final root = snapshot.tasks[id]!;
    final stage = root.node.stage;
    if (newPlan != null) parseDay(newPlan);
    final valid = switch (action) {
      Transition.complete || Transition.archive => board.isActive(root.node),
      Transition.undo => stage == Stage.done,
      Transition.unarchive => stage == Stage.archived,
      Transition.delete => stage != Stage.trash,
      Transition.restore => stage == Stage.trash,
    };
    if (!valid) throw StateError('任务状态已变化');
    if (action == Transition.restore &&
        snapshot.tasks[root.parentId]?.deleted == true) {
      throw StateError('请先恢复回收站中的上级任务');
    }
    final stamp = _time;
    final group = action == Transition.archive || action == Transition.delete
        ? newId()
        : null;
    for (final n in board.subtree(id)) {
      final t = snapshot.tasks[n.id]!;
      if (n.id != id) {
        final include = switch (action) {
          Transition.archive => includeChildren && n.stage == Stage.active,
          Transition.unarchive =>
            includeChildren &&
                n.stage == Stage.archived &&
                root.archiveGroup != null &&
                t.archiveGroup == root.archiveGroup,
          Transition.delete => !t.deleted,
          Transition.restore =>
            root.deletionGroup != null && root.deletionGroup == t.deletionGroup,
          _ => false,
        };
        if (!include) continue;
      }
      final updated = switch (action) {
        Transition.complete => t.copyWith(completedUs: Value(stamp)),
        Transition.undo => t.copyWith(completedUs: const Value(null)),
        Transition.archive => t.copyWith(
          archivedUs: Value(stamp),
          archiveGroup: Value(group),
        ),
        Transition.unarchive => t.copyWith(
          archivedUs: const Value(null),
          archiveGroup: const Value(null),
          planned: n.id == id && (clearPlan || newPlan != null)
              ? Value(newPlan)
              : const Value.absent(),
        ),
        Transition.delete => t.copyWith(
          deleted: true,
          deletedUs: Value(stamp),
          deletionGroup: Value(group),
        ),
        Transition.restore => t.copyWith(
          deleted: false,
          deletedUs: const Value(null),
          deletionGroup: const Value(null),
        ),
      };
      await _save(t, updated);
      if (action == Transition.complete || action == Transition.undo) {
        await _completionChanged(t.id, action);
      }
      if (schedule != null) {
        for (final e in schedule.linked(t.id)) {
          if (e.future(
            DateTime.fromMicrosecondsSinceEpoch(stamp, isUtc: true),
            schedule.settings,
          )) {
            await _changeEvent(e, false, Scope.once, true);
          }
        }
      }
    }
  });

  @override
  Future<List<HistoryItem>> history(String id) async {
    final rows =
        await (db.select(db.changes)
              ..where((c) => c.entityId.equals(id))
              ..orderBy([(c) => OrderingTerm.desc(c.version)]))
            .get();
    return [
      for (final c in rows)
        (
          time: c.occurredUs,
          version: c.version,
          before: jsonDecode(c.beforeJson ?? '{}') as Map<String, dynamic>,
          after: jsonDecode(c.afterJson) as Map<String, dynamic>,
        ),
    ];
  }
}
