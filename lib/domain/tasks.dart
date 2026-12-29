import 'package:timezone/timezone.dart' as tz;

import 'inbox.dart';

part 'tree.dart';
part 'advanced.dart';
part 'repeat.dart';
part 'execution.dart';
part 'day.dart';
part 'calendar.dart';

enum Stage { active, done, archived, trash }

enum TaskOrder { manual, planned, due, priority }

enum Transition { complete, undo, archive, unarchive, delete, restore }

enum ProjectAction { up, down, archive, restore }

String calendarDay(DateTime day) => day.toIso8601String().substring(0, 10);

DateTime parseDay(String input) {
  final day = DateTime.tryParse(input);
  if (day == null ||
      day.year < 1 ||
      input.length != 10 ||
      calendarDay(day) != input) {
    throw const FormatException('日期请使用 YYYY-MM-DD 格式并检查年月日');
  }
  return day;
}

String deviceZone(String? day, String? time) {
  final when = DateTime.tryParse('${day}T$time') ?? DateTime.now();
  final minutes = when.timeZoneOffset.inMinutes;
  String two(int n) => n.toString().padLeft(2, '0');
  return 'UTC${minutes < 0 ? '-' : '+'}${two(minutes.abs() ~/ 60)}:${two(minutes.abs() % 60)}';
}

class TaskFields {
  const TaskFields(
    this.title, {
    this.planned,
    this.due,
    this.dueTime,
    this.zone,
    this.priority = 0,
    this.important = false,
    this.tags = '',
    this.notes = '',
    this.links = '',
    this.minutes,
  });
  final String title, tags, notes, links;
  final String? planned, due, dueTime, zone;
  final int? minutes;
  final int priority;
  final bool important;

  TaskFields withTitle(String value) => _copy(value, planned, important);
  TaskFields withPlan(String? date, {bool? starred}) =>
      _copy(title, date, starred ?? important);
  TaskFields _copy(String value, String? date, bool starred) => TaskFields(
    value,
    planned: date,
    due: due,
    dueTime: dueTime,
    zone: zone,
    priority: priority,
    important: starred,
    tags: tags,
    notes: notes,
    links: links,
    minutes: minutes,
  );
  DateTime? get deadline {
    if (dueTime == null) return null;
    if (due == null ||
        !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(dueTime!)) {
      throw const FormatException('指定时间需要截止日期，时间格式为 HH:mm');
    }
    final name = zone ?? '';
    if (name == 'UTC') return DateTime.parse('${due}T${dueTime}Z');
    final fixed = RegExp(r'^UTC[+-](?:0\d|1[0-4]):[0-5]\d$').hasMatch(name);
    if (fixed) {
      return DateTime.parse('${due}T$dueTime${name.substring(3)}').toUtc();
    }
    final location = tz.timeZoneDatabase.locations[name];
    if (location == null) {
      throw const FormatException('请选择有效时区，例如 Asia/Shanghai');
    }
    final day = parseDay(due!);
    final clock = dueTime!.split(':').map(int.parse).toList();
    final local = tz.TZDateTime(
      location,
      day.year,
      day.month,
      day.day,
      clock.first,
      clock.last,
    );
    if (local.hour != clock.first ||
        local.minute != clock.last ||
        local.day != day.day) {
      throw const FormatException('所选时区不存在该时刻，请检查夏令时');
    }
    return local.toUtc();
  }

  void validate() {
    TaskTitle(title);
    if (planned != null) parseDay(planned!);
    if (due != null) parseDay(due!);
    if (dueTime != null) deadline;
    if (priority < 0 || priority > 3) throw const FormatException('优先级超出范围');
    if (minutes != null && minutes! <= 0) {
      throw const FormatException('预计分钟数必须是正整数');
    }
    for (final link
        in links.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty)) {
      final uri = Uri.tryParse(link);
      if (uri == null ||
          !['http', 'https'].contains(uri.scheme) ||
          uri.host.isEmpty) {
        throw const FormatException('每行填写一个完整的 http 或 https 链接');
      }
    }
  }

  List<String> conflicts(TaskFields? parent) {
    bool after(String? a, String? b) =>
        a != null && b != null && a.compareTo(b) > 0;
    final later = parent?.dueTime != null && dueTime != null
        ? deadline!.isAfter(parent!.deadline!)
        : after(due, parent?.due);
    return [
      if (after(planned, due)) '计划日期晚于截止日期',
      if (later || after(planned, parent?.due)) '子任务晚于父任务截止日期',
    ];
  }

  bool matches(String query) => [
    title,
    tags,
    notes,
  ].any((s) => s.toLowerCase().contains(query.trim().toLowerCase()));

  // A date-only deadline ends at the next local midnight, including on DST days.
  DateTime? get dueSortKey {
    if (due == null) return null;
    if (dueTime != null) return deadline;
    final day = parseDay(due!);
    return DateTime(
      day.year,
      day.month,
      day.day + 1,
    ).subtract(const Duration(microseconds: 1));
  }
}

class Project {
  const Project(
    this.id,
    this.name, {
    this.inbox = false,
    this.archived = false,
    this.position = 0,
  });
  final String id, name;
  final bool inbox, archived;
  final int position;
}

class TaskNode {
  const TaskNode({
    required this.id,
    required this.listId,
    required this.fields,
    this.parentId,
    this.position = 0,
    this.stage = Stage.active,
    this.createdUs = 0,
    this.version = 1,
    this.stateUs,
  });
  final String id, listId;
  final String? parentId;
  final TaskFields fields;
  final int position, createdUs, version;
  final int? stateUs;
  final Stage stage;
}

typedef HistoryItem = ({
  int time,
  int version,
  Map<String, dynamic> before,
  Map<String, dynamic> after,
});

abstract interface class TaskStore implements Inbox {
  Future<void> require(String target, String prerequisite, bool enabled);
  Future<void> logMinutes(String task, int minutes, DateTime at);
  Future<void> removeEffort(String id);
  Future<void> setRoutine(Routine value);
  Future<List<AlertItem>> claimAlerts();
  Future<void> snooze(AlertItem item, int minutes);
  Future<Review> review(String start, int length);
  Future<void> reviseRule(String series, Rule rule);
  Future<void> repeat(String id, Rule rule);
  Future<void> expand(String through);
  Future<void> control(String series, String action, {String? member});
  Future<void> importSeries(
    List<Series> items,
    String source,
    String calendar, {
    bool update = false,
    String? feedId,
  });
  Future<String> subscribe(String url, String calendar);
  Future<String> saveCalendar(PlannerCalendar calendar);
  Future<String> saveBlock(
    Block block, {
    bool syncPlan = false,
    Scope scope = Scope.once,
  });
  Future<void> removeBlock(Block block, {Scope scope = Scope.once});
  Future<String> backup();
  Future<Map<String, int>> preview(String data);
  Future<void> restore(String data);
  Future<void> configure(DaySettings settings);
  Future<void> saveCountdown(Countdown item);
  Stream<Board> watchBoard();
  Future<String> createTask(
    TaskFields fields, {
    String? listId,
    String? parentId,
  });
  Future<void> edit(
    TaskNode node,
    TaskFields fields, {
    Scope scope = Scope.once,
  });
  Future<void> move(String id, String listId, String? parentId);
  Future<void> placeTask(String id, String target, {required bool after});
  Future<void> reorder(String id, int direction);
  Future<void> changeState(
    String id,
    Transition action, {
    bool includeChildren = false,
    String? newPlan,
    bool clearPlan = false,
    bool cancelFuture = false,
  });
  Future<String> createList(String name);
  Future<void> renameList(String id, String name);
  Future<void> manageList(String id, ProjectAction action);
  Future<List<HistoryItem>> history(String id);
}
