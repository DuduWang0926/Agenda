part of 'tasks.dart';

typedef Effort = ({
  String id,
  String task,
  String project,
  int minutes,
  DateTime at,
});
typedef Mark = ({String fingerprint, int? snoozeUs});

enum Signal { plan, due, event, countdown }

const signalNames = ['计划开始', '任务截止', '日程开始', '倒数日'];

class Routine {
  const Routine({
    this.capacity = 270,
    this.key = 'Ctrl+Alt+T',
    this.enabled = false,
    this.clock = '09:00',
    this.advance = 0,
    this.disabled = const {},
    this.overrides = const {},
  });
  final int capacity, advance;
  final String key, clock;
  final bool enabled;
  final Set<String> disabled;
  // -1 mutes a single source. Other values replace the global lead time.
  final Map<String, int> overrides;
  Map<String, dynamic> toJson() => {
    'capacity': capacity,
    'key': key,
    'clock': clock,
    'enabled': enabled,
    'advance': advance,
    'disabled': disabled.toList(),
    'overrides': overrides,
  };
  factory Routine.from(Map m) => Routine(
    capacity: m['capacity'],
    key: m['key'],
    clock: m['clock'],
    enabled: m['enabled'],
    advance: m['advance'],
    disabled: Set<String>.from(m['disabled']),
    overrides: Map<String, int>.from(m['overrides']),
  );
  void validate() {
    if (capacity < 1 || capacity > 1440) {
      throw const FormatException('每日容量应为 1–1440 分钟');
    }
    if (advance < 0 ||
        advance > 43200 ||
        overrides.values.any((n) => n < -1 || n > 43200)) {
      throw const FormatException('提前量应为 0–43200 分钟');
    }
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(clock)) {
      throw const FormatException('时间格式为 HH:mm');
    }
    if (key.isNotEmpty &&
        !RegExp(r'^(Ctrl\+Alt|Ctrl\+Shift|Alt\+Shift)\+[A-Z0-9]$')
            .hasMatch(key)) {
      throw const FormatException('快捷键需使用两个修饰键和一个大写字母或数字');
    }
  }
}

extension Execution on Board {
  Set<String> stalled(DateTime now) {
    final cutoff = now
        .subtract(const Duration(days: 14))
        .microsecondsSinceEpoch;
    final active = {
      for (final n in nodes.values.where(isActive))
        if (!lists[n.listId]!.inbox) n.listId,
    };
    for (final n in nodes.values) {
      if (n.createdUs >= cutoff ||
          n.stage == Stage.done && (n.stateUs ?? 0) >= cutoff) {
        active.remove(n.listId);
      }
    }
    for (final e in efforts) {
      if (e.at.microsecondsSinceEpoch >= cutoff) active.remove(e.project);
    }
    return active;
  }

  List<String> waiting(String id) => [
    for (final pre in requirements[id] ?? const <String>{})
      if (nodes[pre]?.stage != Stage.done) pre,
  ];
  void validateGraph() {
    final pending = <String, int>{};
    final next = <String, List<String>>{};
    for (final pair in requirements.entries) {
      if (!nodes.containsKey(pair.key)) throw StateError('任务不存在');
      pending[pair.key] = pair.value.length;
      for (final id in pair.value) {
        if (!nodes.containsKey(id)) throw StateError('前置任务不存在');
        if (id == pair.key) throw StateError('不能依赖自身');
        pending.putIfAbsent(id, () => 0);
        (next[id] ??= []).add(pair.key);
      }
    }
    final queue = pending.keys.where((id) => pending[id] == 0).toList();
    for (var i = 0; i < queue.length; i++) {
      for (final target in next[queue[i]] ?? const <String>[]) {
        pending[target] = pending[target]! - 1;
        if (pending[target] == 0) queue.add(target);
      }
    }
    if (queue.length != pending.length) throw StateError('前置任务会形成循环依赖');
  }

  int actual(String id) =>
      efforts.where((e) => e.task == id).fold(0, (v, e) => v + e.minutes);
  Set<String> leaves(Set<String> selected) {
    final parents = <String>{};
    for (final id in selected) {
      var p = nodes[id]?.parentId;
      while (p != null && parents.add(p)) {
        p = nodes[p]?.parentId;
      }
    }
    return selected.difference(parents);
  }
}

DateTime wallTime(String day, String clock, DaySettings settings) {
  final zone = settings.zone;
  if (zone.isEmpty) return DateTime.parse('$day $clock').toUtc();
  final d = civilDate(day), parts = clock.split(':');
  return tz.TZDateTime(
    tz.getLocation(zone),
    d.year,
    d.month,
    d.day,
    int.parse(parts.first),
    int.parse(parts.last),
  ).toUtc();
}

int overlapMinutes(Block e, DateTime start, DateTime end) {
  if (e.allDay) return 0;
  final a = e.begins, b = e.finishes;
  final span = (b.isBefore(end) ? b : end).difference(
    a.isAfter(start) ? a : start,
  );
  return span.isNegative ? 0 : span.inMinutes;
}

class Load {
  Load(this.values, this.missing, this.capacity);
  final Map<String, int> values;
  final Set<String> missing;
  final int capacity;
  int get minutes => values.values.fold(0, (a, b) => a + b);
  int get over => (minutes - capacity).clamp(0, minutes);
}

class AlertItem {
  AlertItem(this.id, this.title, this.time, this.fingerprint);
  final String id, title, fingerprint;
  final DateTime time;
  bool ready(DateTime now) =>
      !now.isBefore(time) && now.difference(time) < const Duration(minutes: 1);
}

extension WorkDay on DayView {
  Load get load {
    final start = wallTime(today, '00:00', settings),
        end = wallTime(shiftDate(today, 1), '00:00', settings);
    final assigned = <String, int>{};
    for (final e in board.blocks.values) {
      final id = e.taskId;
      if (id == null || e.allDay || !board.isActive(board.nodes[id]!)) continue;
      assigned[id] = (assigned[id] ?? 0) + overlapMinutes(e, start, end);
    }
    final tasks = board.leaves({
      ...ids(Filter.today),
      for (final p in assigned.entries)
        if (p.value > 0) p.key,
    });
    final values = <String, int>{}, missing = <String>{};
    for (final id in tasks) {
      final estimate = board.nodes[id]!.fields.minutes;
      if (assigned.containsKey(id)) {
        values[id] = assigned[id]!;
      } else if (estimate == null) {
        missing.add(id);
      } else {
        values[id] = (estimate - board.actual(id)).clamp(0, estimate);
      }
    }
    return Load(values, missing, board.routine.capacity);
  }

  List<AlertItem> get alerts {
    final r = board.routine;
    if (!r.enabled) return [];
    final items = <AlertItem>[];
    void add(
      Signal type,
      String id,
      String title,
      DateTime target,
      String revision,
    ) {
      final key = '${type.name}:$id';
      final advance = r.overrides[key] ?? r.advance;
      if (advance < 0 || r.disabled.contains(type.name)) return;
      final time = target.subtract(Duration(minutes: advance));
      final stamp = '${time.microsecondsSinceEpoch}/$revision';
      final mark = board.marks[key];
      DateTime delivery = time;
      // Editing notes or undoing completion cannot re-send an already
      // delivered alarm in the same minute. A changed source invalidates snooze.
      if (mark != null &&
          mark.fingerprint != stamp &&
          mark.fingerprint.startsWith('${time.microsecondsSinceEpoch}/')) {
        return;
      }
      if (mark?.fingerprint == stamp) {
        if (mark!.snoozeUs == null) return;
        delivery = DateTime.fromMicrosecondsSinceEpoch(
          mark.snoozeUs!,
          isUtc: true,
        );
      }
      items.add(
        AlertItem(key, '${signalNames[type.index]} · $title', delivery, stamp),
      );
    }

    DateTime at(String d) => wallTime(d, r.clock, settings);
    bool active(String? id) =>
        id == null ||
        board.nodes[id] != null && board.isActive(board.nodes[id]!);
    for (final n in board.nodes.values.where(board.isActive)) {
      final f = n.fields;
      if (f.planned != null) {
        add(Signal.plan, n.id, f.title, at(f.planned!), n.version.toString());
      }
      if (f.due != null) {
        add(
          Signal.due,
          n.id,
          f.title,
          f.deadline ?? at(f.due!),
          n.version.toString(),
        );
      }
    }
    for (final e in board.blocks.values) {
      if (active(e.taskId)) {
        add(
          Signal.event,
          e.id!,
          e.title,
          e.allDay ? at(e.start) : e.begins,
          '${e.version}:${board.nodes[e.taskId]?.version}',
        );
      }
    }
    for (final c in events()) {
      final d = target(c);
      if (d != null && active(c.taskId)) {
        add(
          Signal.countdown,
          c.id!,
          c.name,
          at(d),
          '${c.version}:${board.nodes[c.taskId]?.version}:${board.blocks[c.eventId]?.version}',
        );
      }
    }
    items.sort((a, b) => a.time.compareTo(b.time));
    return items;
  }
}

class Review {
  Review(this.board, this.start, this.length) {
    final a = wallTime(start, '00:00', board.settings);
    final end = shiftDate(start, length);
    final z = wallTime(end, '00:00', board.settings);
    bool within(String d) => d.compareTo(start) >= 0 && d.compareTo(end) < 0;
    for (final t in board.nodes.values) {
      if (t.stage == Stage.trash || board.hidden.contains(t.id)) continue;
      final p = t.fields.planned;
      if (p != null && within(p)) planned.add(t.id);
      if (t.stateUs != null &&
          within(
            calendarDay(
              board.settings.local(
                DateTime.fromMicrosecondsSinceEpoch(t.stateUs!, isUtc: true),
              ),
            ),
          )) {
        if (t.stage == Stage.done) completed.add(t.id);
        if (t.stage == Stage.archived) archived.add(t.id);
      }
      if (board.isActive(t) && p != null && p.compareTo(end) < 0) {
        open.add(t.id);
        if (p.compareTo(start) < 0) carried.add(t.id);
      }
    }
    for (final id in board.leaves(planned)) {
      estimated += board.nodes[id]!.fields.minutes ?? 0;
    }
    for (final e in board.blocks.values) {
      if (e.taskId != null) scheduled += overlapMinutes(e, a, z);
    }
    for (final e in board.efforts) {
      if (!e.at.isBefore(a) && e.at.isBefore(z)) {
        actual += e.minutes;
        projects[e.project] = (projects[e.project] ?? 0) + e.minutes;
      }
    }
    for (final id in board.leaves(completed)) {
      final estimate = board.nodes[id]!.fields.minutes;
      if (estimate != null) deviation += board.actual(id) - estimate;
    }
  }
  final Board board;
  final String start;
  final int length;
  final completed = <String>{},
      archived = <String>{},
      planned = <String>{},
      open = <String>{},
      carried = <String>{};
  final projects = <String, int>{};
  int estimated = 0, scheduled = 0, actual = 0, deviation = 0;
}
