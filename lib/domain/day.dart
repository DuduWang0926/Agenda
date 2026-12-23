part of 'tasks.dart';

enum Filter {
  today,
  week,
  month,
  start,
  end,
  due,
  overdue,
  unplanned,
  important,
}

class DaySettings {
  const DaySettings({
    this.start = 5,
    this.scale = 100,
    this.showDue = true,
    this.end = 5,
    this.weekStart = 1,
    this.zone = '',
  });
  final int start, end, weekStart, scale;
  final bool showDue;
  final String zone;
  void validate() {
    if (![90, 100, 110, 120].contains(scale)) {
      throw const FormatException('显示比例无效');
    }
    if (start < 0 || end < 0) {
      throw const FormatException('窗口请输入有效的非负天数');
    }
    if (weekStart < 1 || weekStart > 7) throw const FormatException('周起点无效');
    if (zone.isNotEmpty &&
        zone != 'UTC' &&
        !tz.timeZoneDatabase.locations.containsKey(zone)) {
      throw const FormatException('请输入地区时区，如 Asia/Shanghai 或 UTC');
    }
  }

  DateTime local(DateTime time) => zone.isEmpty
      ? time.toLocal()
      : zone == 'UTC'
      ? time.toUtc()
      : tz.TZDateTime.from(time, tz.getLocation(zone));
}

class Countdown {
  const Countdown(
    this.name, {
    this.id,
    this.version = 0,
    this.target,
    this.taskId,
    this.eventId,
    this.notes = '',
    this.color = 0xff096d62,
    this.pinned = false,
    this.annual = false,
    this.archived = false,
  });
  final String name, notes;
  final String? id, target, taskId, eventId;
  final int color, version;
  final bool pinned, annual, archived;
  Countdown archive(bool value) => Countdown(
    name,
    id: id,
    version: version,
    target: target,
    taskId: taskId,
    eventId: eventId,
    notes: notes,
    color: color,
    pinned: pinned,
    annual: annual,
    archived: value,
  );
}

// Calendar arithmetic uses day labels only, independent of DST and elapsed hours.
DateTime _civil(String day) => DateTime.parse('${day}T00:00Z');

class DayView {
  DayView(this.board, this.now, {this.offset = 0, this.deviceTime}) {
    for (final n in board.nodes.values) {
      if (n.stage == Stage.done &&
          n.stateUs != null &&
          calendarDay(
                local(
                  DateTime.fromMicrosecondsSinceEpoch(n.stateUs!, isUtc: true),
                ),
              ) ==
              today) {
        completed++;
      }
      if (!board.isActive(n)) continue;
      final f = n.fields, p = f.planned;
      void add(Filter key) => ids(key).add(n.id);
      if (f.important) add(Filter.important);
      if (p == null) {
        add(Filter.unplanned);
      } else {
        final days = distance(p);
        if (days <= 0) {
          add(Filter.today);
        } else if (days <= settings.start) {
          add(Filter.start);
        }
        final date = _civil(p);
        if (!date.isBefore(week) &&
            date.isBefore(week.add(const Duration(days: 7)))) {
          add(Filter.week);
        }
        if (date.year == month.year && date.month == month.month) {
          add(Filter.month);
        }
      }
      final due = dueDay(f);
      if (due == null) continue;
      final days = distance(due);
      if (f.deadline?.isBefore(now) ?? (days < 0)) {
        add(Filter.overdue);
      } else if (days == 0) {
        add(Filter.due);
      } else if (days > 0 && days <= settings.end) {
        add(Filter.end);
      }
    }
  }
  final LocalTime? deviceTime;
  DateTime local(DateTime instant) =>
      settings.zone.isEmpty && deviceTime != null
      ? deviceTime!(instant.toUtc())
      : settings.local(instant);
  final Board board;
  final DateTime now;
  final int offset;
  DaySettings get settings => board.settings;
  late final today = calendarDay(local(now));
  late final date = _civil(today);
  late final week = date.add(
    Duration(days: 7 * offset - (date.weekday - settings.weekStart) % 7),
  );
  late final month = DateTime.utc(date.year, date.month + offset);
  int completed = 0;
  final _groups = {for (final key in Filter.values) key: <String>{}};
  Set<String> ids(Filter key) => _groups[key]!;
  int get visibleCount => {
    for (final key in [
      Filter.today,
      Filter.start,
      Filter.end,
      Filter.overdue,
      Filter.due,
    ])
      ...ids(key),
  }.length;
  int distance(String day) => _civil(day).difference(date).inDays;
  String? dueDay(TaskFields f) =>
      f.dueTime == null ? f.due : calendarDay(local(f.deadline!));
  String? target(Countdown item) {
    final source = board.nodes[item.taskId];
    final raw = item.eventId != null
        ? board.blocks[item.eventId]?.firstDay(settings)
        : item.taskId == null
        ? item.target
        : source == null || source.stage == Stage.trash
        ? null
        : dueDay(source.fields);
    if (raw == null || !item.annual || distance(raw) >= 0) return raw;
    final original = _civil(raw);
    DateTime anniversary(int year) => DateTime.utc(
      year,
      original.month,
      original.day.clamp(1, DateTime.utc(year, original.month + 1, 0).day),
    );
    final current = anniversary(date.year);
    return calendarDay(
      current.isBefore(date) ? anniversary(date.year + 1) : current,
    );
  }

  List<Countdown> events({bool archived = false}) =>
      board.countdowns.where((e) => e.archived == archived).toList()
        ..sort((a, b) {
          if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
          final result = (target(a) ?? '~').compareTo(target(b) ?? '~');
          return result != 0 ? result : a.name.compareTo(b.name);
        });
}
