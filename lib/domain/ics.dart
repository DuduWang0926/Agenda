import 'dart:convert';

import 'tasks.dart';

const _days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
String _escape(String v) => v
    .replaceAll('\\', '\\\\')
    .replaceAll('\r', '')
    .replaceAll('\n', r'\n')
    .replaceAll(',', r'\,')
    .replaceAll(';', r'\;');
String _unescape(String v) => v.replaceAllMapped(
  RegExp(r'\\(.)'),
  (m) => ['N', 'n'].contains(m[1]) ? '\n' : m[1]!,
);
String _compact(String d) =>
    d.replaceAll('-', '').replaceAll(' ', 'T').replaceAll(':', '') +
    (d.length > 10 ? '00' : '');
String _line(String name, Block e, String d) {
  if (e.allDay) return '$name;VALUE=DATE:${_compact(d)}';
  if (e.zone.startsWith('UTC')) {
    final instant = TaskFields(
      'ICS',
      due: d.substring(0, 10),
      dueTime: d.substring(11),
      zone: e.zone,
    ).deadline!;
    return '$name:${_compact(minuteLabel(instant))}Z';
  }
  return '$name;TZID=${e.zone}:${_compact(d)}';
}

String _fold(String line) {
  final out = StringBuffer();
  var bytes = 0;
  for (final rune in line.runes) {
    final ch = String.fromCharCode(rune), size = utf8.encode(ch).length;
    if (bytes + size > 75) {
      out.write('\r\n ');
      bytes = 1;
    }
    out.write(ch);
    bytes += size;
  }
  return out.toString();
}

String exportIcs(Board b, String calendar) {
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Agenda//Calendar//ZH',
  ];
  void write(
    Block e,
    String uid, {
    Series? series,
    String? original,
    bool following = false,
  }) {
    lines.addAll([
      'BEGIN:VEVENT',
      'UID:${_escape(uid)}',
      'DTSTAMP:${_compact(minuteLabel(DateTime.now().toUtc()))}Z',
      'SUMMARY:${_escape(e.title)}',
      _line('DTSTART', e, e.start),
      _line('DTEND', e, e.end),
      'DESCRIPTION:${_escape(e.notes)}',
      'LOCATION:${_escape(e.location)}',
    ]);
    if (series != null) {
      final r = series.rule, base = decodeBlock(series.seeds[r.start]);
      String identity(String name, String key) =>
          _line(name, base, key + base.start.substring(10));
      if (original != null) {
        lines.add(
          identity(
            following ? 'RECURRENCE-ID;RANGE=THISANDFUTURE' : 'RECURRENCE-ID',
            original,
          ),
        );
      } else {
        final stop = series.stop;
        final through = stop == null ? r.until : shiftDate(stop, -1);
        final count = through == null ? r.count : r.dates(through).length;
        final dayShift = !e.allDay && e.zone.startsWith('UTC')
            ? daysBetween(e.start, calendarDay(e.begins))
            : 0;
        if (r.count != 1) {
          final parts = [
            'FREQ=${r.freq}',
            'INTERVAL=${r.parity == 0 ? r.interval : 2}',
            if (r.weekdays.isNotEmpty)
              'BYDAY=${r.weekdays.map((i) => _days[(i - 1 + dayShift) % 7]).join(",")}',
            if (count != null) 'COUNT=$count',
          ];
          lines.add('RRULE:${parts.join(";")}');
        }
        for (final k in series.exceptions.keys.where(
          (k) => series.exceptions[k] == null,
        )) {
          lines.add(identity('EXDATE', k));
        }
      }
    }
    lines.add('END:VEVENT');
  }

  for (final e in b.blocks.values.where(
    (e) => e.calendarId == calendar && !b.membership.containsKey(e.id),
  )) {
    write(e, '${e.id}@agenda');
  }
  for (final s in b.series.where((s) => !s.subscription && !s.task)) {
    final base = decodeBlock(s.seeds[s.rule.start]);
    if (base.calendarId != calendar ||
        s.stop != null && s.stop!.compareTo(s.rule.start) <= 0) {
      continue;
    }
    final uid = s.uid.isEmpty ? '${s.id}@agenda' : s.uid;
    if (s.rule.count == 1) {
      final e = b.blocks[s.members[s.rule.start]];
      if (e != null) write(e, uid);
      continue;
    }
    write(base, uid, series: s);
    for (final k in s.seeds.keys.where(
      (k) => k != s.rule.start && !s.hidden(k),
    )) {
      write(
        decodeBlock(s.seeds[k]),
        uid,
        series: s,
        original: k,
        following: true,
      );
    }
    for (final k in s.exceptions.keys.where((k) => !s.hidden(k))) {
      write(decodeBlock(s.exceptions[k]), uid, series: s, original: k);
    }
  }
  return [...lines, 'END:VCALENDAR', ''].map(_fold).join('\r\n');
}

class _Property {
  _Property(String line)
    : params = line.substring(0, line.indexOf(':')).split(';'),
      value = line.substring(line.indexOf(':') + 1);
  final List<String> params;
  final String value;
  String get name => params.first.toUpperCase();
  String? get tz => params
      .where((s) => s.startsWith('TZID='))
      .firstOrNull
      ?.substring(5)
      .replaceAll('"', '');
}

String _label(String v) {
  if (!RegExp(r'^\d{8}(T\d{4}(00)?Z?)?$').hasMatch(v)) {
    throw FormatException('仅支持分钟精度的日期时间 $v');
  }
  final d = '${v.substring(0, 4)}-${v.substring(4, 6)}-${v.substring(6, 8)}';
  parseDay(d);
  return v.length == 8 ? d : '$d ${v.substring(9, 11)}:${v.substring(11, 13)}';
}

class _Event {
  _Event(String text)
    : props = [
        for (final l in text.split('\n'))
          if (l.contains(':')) _Property(l),
      ];
  final List<_Property> props;
  _Property? get(String name) => props.where((p) => p.name == name).firstOrNull;
  String text(String key) => _unescape(get(key)?.value ?? '');
  Block block(String fallback) {
    final a = get('DTSTART')!, z = get('DTEND');
    final start = _label(a.value), all = start.length == 10;
    final zone = a.value.endsWith('Z') ? 'UTC' : a.tz ?? fallback;
    if (z != null &&
        !all &&
        (z.value.endsWith('Z') ? 'UTC' : z.tz ?? fallback) != zone) {
      throw const FormatException('起止时区不同');
    }
    final end = z == null && all ? shiftDate(start, 1) : _label(z!.value);
    return Block(
      text('SUMMARY'),
      start,
      end,
      zone: zone,
      allDay: all,
      notes: text('DESCRIPTION'),
      location: text('LOCATION'),
    )..validate();
  }

  Series series(String zone) {
    final e = block(zone);
    final start = e.start.substring(0, 10);
    final raw = get('RRULE')?.value;
    if (get('RDATE') != null) throw const FormatException('暂不支持 RDATE');
    final parts = <String, String>{};
    for (final p in raw?.split(';') ?? <String>[]) {
      final pair = p.split('=');
      if (![
        'FREQ',
        'COUNT',
        'INTERVAL',
        'UNTIL',
        'BYDAY',
        'WKST',
      ].contains(pair.first)) {
        throw FormatException('暂不支持 $p');
      }
      parts[pair.first] = pair[1];
    }
    if (parts['WKST'] != null && parts['WKST'] != 'MO' ||
        parts.containsKey('BYDAY') && parts['FREQ'] != 'WEEKLY') {
      throw const FormatException('不支持该周规则');
    }
    String? lastDate(String? raw) {
      if (raw == null) return null;
      final date = _label(raw.substring(0, 8));
      if (e.allDay || raw.length == 8) return date;
      final until = DateTime.parse(raw);
      final local = until.isUtc
          ? DaySettings(zone: e.zone).local(until)
          : until;
      final day = calendarDay(local);
      return minuteLabel(local).substring(11).compareTo(e.start.substring(11)) <
              0
          ? shiftDate(day, -1)
          : day;
    }

    final rule = Rule(
      start,
      freq: raw == null ? 'DAILY' : parts['FREQ']!,
      interval: int.parse(parts['INTERVAL'] ?? '1'),
      count: raw == null
          ? 1
          : parts['COUNT'] == null
          ? null
          : int.parse(parts['COUNT']!),
      until: lastDate(parts['UNTIL']),
      weekdays: [
        for (final day in parts['BYDAY']?.split(',') ?? <String>[])
          _days.indexOf(day) + 1,
      ],
    );
    final item = Series('', rule, uid: text('UID'), seeds: {start: e.encode()});
    for (final p in props.where((p) => p.name == 'EXDATE')) {
      for (final v in p.value.split(',')) {
        item.exceptions[_original(v, e)] = null;
      }
    }
    if (text('STATUS') == 'CANCELLED') item.stop = start;
    return item;
  }
}

String _original(String v, Block base) {
  final d = _label(v);
  if (v.endsWith('Z') && !base.allDay) {
    return calendarDay(DaySettings(zone: base.zone).local(DateTime.parse(v)));
  }
  return d.substring(0, 10);
}

class IcsPreview {
  final items = <Series>[];
  final errors = <String>[];
  IcsPreview(String input, {String zone = ''}) {
    final data = input
        .replaceFirst('\ufeff', '')
        .replaceAll('\r', '')
        .replaceAll(RegExp(r'\n[ \t]'), '')
        .trim();
    if (!data.startsWith('BEGIN:VCALENDAR\n') ||
        !data.endsWith('END:VCALENDAR')) {
      throw const FormatException('ICS 文件不完整');
    }
    final groups = <String, List<_Event>>{};
    for (final part in data.split('BEGIN:VEVENT').skip(1)) {
      if (!part.contains('END:VEVENT')) {
        errors.add('事件未结束');
        continue;
      }
      final event = _Event(part.split('END:VEVENT').first);
      final uid = event.text('UID');
      if (uid.isEmpty) {
        errors.add('事件缺少 UID');
        continue;
      }
      (groups[uid] ??= []).add(event);
    }
    for (final group in groups.entries) {
      try {
        final master = group.value.singleWhere(
          (e) => e.get('RECURRENCE-ID') == null,
        );
        final s = master.series(zone);
        final base = decodeBlock(s.seeds[s.rule.start]);
        for (final e in group.value.where((e) => e != master)) {
          final rid = e.get('RECURRENCE-ID')!;
          final key = _original(rid.value, base);
          final following = rid.params.contains('RANGE=THISANDFUTURE');
          if (e.text('STATUS') == 'CANCELLED') {
            if (following) {
              s.stop = key;
            } else {
              s.exceptions[key] = null;
            }
          } else {
            (following ? s.seeds : s.exceptions)[key] = e.block(zone).encode();
          }
        }
        items.add(s);
      } catch (e) {
        errors.add('${group.key} · $e');
      }
    }
  }
}
