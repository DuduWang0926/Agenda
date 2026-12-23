part of 'tasks.dart';

class PlannerCalendar {
  const PlannerCalendar(
    this.name,
    this.color, {
    this.id,
    this.visible = true,
    this.version = 0,
  });
  static const personal = PlannerCalendar('个人', 0xff096d62, id: 'personal');
  final String? id;
  final String name;
  final int color, version;
  final bool visible;
  PlannerCalendar toggle() =>
      PlannerCalendar(name, color, id: id, version: version, visible: !visible);
}

String minuteLabel(DateTime d) =>
    '${calendarDay(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

class Block {
  const Block(
    this.title,
    this.start,
    this.end, {
    required this.zone,
    this.id,
    this.version = 0,
    this.calendarId = 'personal',
    this.taskId,
    this.allDay = false,
    this.location = '',
    this.notes = '',
    this.color,
  });
  final String title, start, end, calendarId, zone, location, notes;
  final String? id, taskId;
  final int version;
  final int? color;
  final bool allDay;
  String get resolvedZone => zone.isEmpty && !allDay && start.length == 16
      ? deviceZone(start.substring(0, 10), start.substring(11))
      : zone;
  DateTime _instant(String label) {
    if (label.length != 16 || label[10] != ' ') {
      throw const FormatException('时间格式为 YYYY-MM-DD HH:mm');
    }
    final date = label.substring(0, 10), clock = label.substring(11);
    parseDay(date);
    return TaskFields(
      title,
      due: date,
      dueTime: clock,
      zone: resolvedZone,
    ).deadline!;
  }

  DateTime get begins => _instant(start);
  DateTime get finishes => _instant(end);
  void validate() {
    if (title.trim().isEmpty) throw const FormatException('请填写日程标题');
    if (allDay) {
      parseDay(start);
      parseDay(end);
    }
    if (allDay ? start.compareTo(end) >= 0 : !begins.isBefore(finishes)) {
      throw const FormatException('结束必须晚于开始，全天结束日期不包含当天');
    }
  }

  String firstDay(DaySettings s) =>
      allDay ? start : calendarDay(s.local(begins));
  String lastDay(DaySettings s) => allDay
      ? calendarDay(_civil(end).subtract(const Duration(days: 1)))
      : calendarDay(
          s.local(finishes.subtract(const Duration(microseconds: 1))),
        );
  bool future(DateTime now, DaySettings s) => allDay
      ? start.compareTo(calendarDay(s.local(now))) > 0
      : begins.isAfter(now);
  String label(DaySettings s) => allDay
      ? '$start 全天 · 至 ${lastDay(s)}'
      : '${minuteLabel(s.local(begins))} – ${minuteLabel(s.local(finishes))}';
}

typedef Lane = ({Block block, int column, int columns, int top, int bottom});

extension Schedule on Board {
  List<Block> linked(String id) =>
      blocks.values.where((e) => e.taskId == id).toList()
        ..sort((a, b) => a.label(settings).compareTo(b.label(settings)));
  List<Block> onDay(String date) {
    final visible = calendars.where((c) => c.visible).map((c) => c.id).toSet();
    return blocks.values
        .where(
          (e) =>
              visible.contains(e.calendarId) &&
              e.firstDay(settings).compareTo(date) <= 0 &&
              e.lastDay(settings).compareTo(date) >= 0,
        )
        .toList()
      ..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.allDay
            ? a.title.compareTo(b.title)
            : a.begins.compareTo(b.begins);
      });
  }

  // Assign a free column in each connected group of overlapping time blocks.
  List<Lane> lanes(String date) {
    final result = <Lane>[];
    final ends = <int>[];
    final group = <Lane>[];
    void flush() {
      for (final e in group) {
        result.add((
          block: e.block,
          column: e.column,
          columns: ends.length,
          top: e.top,
          bottom: e.bottom,
        ));
      }
      ends.clear();
      group.clear();
    }

    int minute(DateTime d) => d.hour * 60 + d.minute;
    for (final e in onDay(date).where((e) => !e.allDay)) {
      final start = settings.local(e.begins), end = settings.local(e.finishes);
      final top = calendarDay(start) == date ? minute(start) : 0;
      final bottom = calendarDay(end) == date ? minute(end) : 1440;
      if (ends.every((v) => v <= top)) flush();
      var col = ends.indexWhere((v) => v <= top);
      if (col < 0) {
        col = ends.length;
        ends.add(0);
      }
      ends[col] = bottom.clamp(top + 1, 1440);
      group.add((
        block: e,
        column: col,
        columns: 0,
        top: top,
        bottom: ends[col],
      ));
    }
    flush();
    return result;
  }
}
