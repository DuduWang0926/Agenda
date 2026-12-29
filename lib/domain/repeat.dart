part of 'tasks.dart';

enum Scope { once, following, all }

DateTime civilDate(String d) => DateTime.parse('${d.substring(0, 10)}T00:00Z');
int daysBetween(String a, String b) =>
    civilDate(b).difference(civilDate(a)).inDays;
String shiftDate(String d, int days) =>
    calendarDay(civilDate(d).add(Duration(days: days))) + d.substring(10);

class Rule {
  Rule(
    this.start, {
    this.freq = 'DAILY',
    this.interval = 1,
    this.weekdays = const [],
    this.count,
    this.until,
    this.semester,
    this.parity = 0,
  }) {
    parseDay(start);
    if (until != null) parseDay(until!);
    if (semester != null) parseDay(semester!);
    if (!['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY', 'AFTER'].contains(freq) ||
        interval < 1 ||
        (count ?? 1) < 1 ||
        weekdays.any((n) => n < 1 || n > 7) ||
        (until ?? start).compareTo(start) < 0) {
      throw const FormatException('请检查重复周期和结束条件');
    }
    if (parity != 0 &&
        (semester == null ||
            freq != 'WEEKLY' ||
            daysBetween(semester!, start) < 0 ||
            civilDate(semester!).weekday != 1)) {
      throw const FormatException('单双周需要填写第一周周一日期');
    }
  }
  final String start, freq;
  bool get afterCompletion => freq == 'AFTER';
  final int interval, parity;
  final List<int> weekdays;
  final int? count;
  final String? until, semester;
  Map<String, dynamic> toJson() => {
    'start': start,
    'freq': freq,
    'interval': interval,
    'days': weekdays,
    'count': count,
    'until': until,
    'semester': semester,
    'parity': parity,
  };
  factory Rule.from(Map m) => Rule(
    m['start'],
    freq: m['freq'],
    interval: m['interval'],
    weekdays: List<int>.from(m['days']),
    count: m['count'],
    until: m['until'],
    semester: m['semester'],
    parity: m['parity'],
  );
  Iterable<String> dates(String through) sync* {
    if (afterCompletion) {
      if (start.compareTo(through) <= 0) yield start;
      return;
    }
    final a = civilDate(start);
    final last = civilDate(
      until != null && until!.compareTo(through) < 0 ? until! : through,
    );
    var emitted = 0;
    for (var d = a; !d.isAfter(last); d = d.add(const Duration(days: 1))) {
      final delta = d.difference(a).inDays;
      final matches = switch (freq) {
        'DAILY' => delta % interval == 0,
        'WEEKLY' =>
          (delta + a.weekday - 1) ~/ 7 % interval == 0 &&
              (weekdays.isEmpty
                  ? d.weekday == a.weekday
                  : weekdays.contains(d.weekday)) &&
              (parity == 0 ||
                  d.difference(civilDate(semester!)).inDays ~/ 7 % 2 ==
                      parity - 1),
        'MONTHLY' =>
          d.day == a.day &&
              ((d.year - a.year) * 12 + d.month - a.month) % interval == 0,
        _ =>
          d.month == a.month &&
              d.day == a.day &&
              (d.year - a.year) % interval == 0,
      };
      if (matches) {
        yield calendarDay(d);
        if (++emitted == count) return;
      }
    }
  }
}

extension CopyBlock on Block {
  Block at(
    String a,
    String b, {
    String? key,
    int revision = 0,
    String? calendar,
  }) => Block(
    title,
    a,
    b,
    zone: resolvedZone,
    id: key,
    version: revision,
    calendarId: calendar ?? calendarId,
    allDay: allDay,
    taskId: taskId,
    notes: notes,
    location: location,
    color: color,
  );
  Block shifted(int n, {Block? old, String? calendar}) => at(
    shiftDate(start, n),
    shiftDate(end, n),
    key: old?.id,
    revision: old?.version ?? 0,
    calendar: calendar,
  );
  Map<String, dynamic> encode() => {
    'title': title,
    'start': start,
    'end': end,
    'zone': resolvedZone,
    'calendar': calendarId,
    'all': allDay,
    'task': taskId,
    'notes': notes,
    'location': location,
    'color': color,
  };
}

Block decodeBlock(Map m) => Block(
  m['title'],
  m['start'],
  m['end'],
  zone: m['zone'],
  calendarId: m['calendar'],
  allDay: m['all'],
  taskId: m['task'],
  notes: m['notes'],
  location: m['location'],
  color: m['color'],
);

class Series {
  Series(
    this.id,
    this.rule, {
    this.source = '',
    this.uid = '',
    this.feed = false,
    this.success,
    this.stop,
    this.paused = false,
    Set<String>? excluded,
    Map<String, String>? members,
    Map<String, int>? generatedVersions,
    Map<String, dynamic>? seeds,
    Map<String, dynamic>? exceptions,
  }) : excluded = excluded ?? {},
       members = members ?? {},
       generatedVersions = generatedVersions ?? {},
       seeds = seeds ?? {},
       exceptions = exceptions ?? {};
  final String id, source, uid;
  final bool feed;
  String? success, stop;
  bool paused;
  final Set<String> excluded;
  Rule rule;
  final Map<String, String> members;
  // Track the last automatically generated revision so an undo cannot
  // hide an occurrence which has subsequently been edited.
  final Map<String, int> generatedVersions;
  // Each segment is anchored at an original date, independent of moved dates.
  final Map<String, dynamic> seeds, exceptions;
  bool get subscription => feed && uid.isEmpty;
  bool get task => !subscription && seeds.values.first['listId'] != null;
  String anchor(String date) =>
      (seeds.keys.where((k) => k.compareTo(date) <= 0).toList()..sort()).last;
  Block event(String date) {
    final k = anchor(date);
    return decodeBlock(seeds[k]).shifted(daysBetween(k, date));
  }

  String key(String member) =>
      members.keys.singleWhere((k) => members[k] == member);
  bool hidden(String date) =>
      excluded.contains(date) ||
      exceptions.containsKey(date) && exceptions[date] == null ||
      !rule.afterCompletion && stop != null && date.compareTo(stop!) >= 0;
  Map<String, dynamic> toJson() => {
    'rule': rule,
    'source': source,
    'uid': uid,
    'feed': feed,
    'success': success,
    'stop': stop,
    'paused': paused,
    'excluded': excluded.toList(),
    'members': members,
    if (rule.afterCompletion) 'generatedVersions': generatedVersions,
    'seeds': seeds,
    'exceptions': exceptions,
  };
  factory Series.from(String id, Map m) => Series(
    id,
    Rule.from(m['rule']),
    source: m['source'],
    uid: m['uid'],
    feed: m['feed'],
    success: m['success'],
    stop: m['stop'],
    paused: m['paused'],
    excluded: Set<String>.from(m['excluded'] ?? []),
    members: Map<String, String>.from(m['members']),
    generatedVersions: Map<String, int>.from(m['generatedVersions'] ?? {}),
    seeds: m['seeds'],
    exceptions: m['exceptions'],
  );
}
