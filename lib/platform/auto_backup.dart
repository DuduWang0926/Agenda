import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../domain/inbox.dart';
import '../domain/tasks.dart';

/// This device's schedule and paths are deliberately outside the backup.
class AutoBackup extends ChangeNotifier {
  AutoBackup(this.store, this.folder, this.clock);
  final TaskStore store;
  final Directory folder;
  final Clock clock;
  static const intervals = {0: '关闭', 1: '每小时', 24: '每天', 168: '每周'};
  static const keep = 7;
  static final _pattern = RegExp(r'^Agenda-auto-(\d{15,18})\.agenda$');
  File get _plan => File('${folder.path}/interval-hours');
  Timer? _timer;
  int hours = 0;
  bool busy = false, _closed = false;
  String? error;
  List<File> snapshots = [];
  DateTime time(File f) => DateTime.fromMicrosecondsSinceEpoch(
    int.parse(_pattern.firstMatch(f.uri.pathSegments.last)!.group(1)!),
  );
  DateTime? get next => hours == 0 || snapshots.isEmpty
      ? null
      : time(snapshots.first).add(Duration(hours: hours));
  void _notify() {
    if (!_closed) notifyListeners();
  }

  Future<void> _scan() async {
    if (!await folder.exists()) {
      snapshots = [];
      return;
    }
    final files = await folder
        .list(followLinks: false)
        .where((e) => e is File && _pattern.hasMatch(e.uri.pathSegments.last))
        .cast<File>()
        .toList();
    files.sort((a, b) => time(b).compareTo(time(a)));
    snapshots = files;
  }

  void _schedule() {
    _timer?.cancel();
    if (!_closed && hours != 0) {
      _timer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => unawaited(check()),
      );
    }
  }

  Future<void> start() async {
    try {
      if (await _plan.exists()) {
        final value = int.parse(await _plan.readAsString());
        if (!intervals.containsKey(value)) throw const FormatException();
        hours = value;
      }
      await _scan();
      _schedule();
      _notify();
      await check();
    } catch (_) {
      error = '无法读取自动备份目录或计划，请检查存储权限。';
      _notify();
    }
  }

  Future<void> configure(int value) async {
    if (_closed || busy || !intervals.containsKey(value)) return;
    busy = true;
    _notify();
    try {
      await folder.create(recursive: true);
      final tmp = File('${_plan.path}.tmp');
      await tmp.writeAsString('$value', flush: true);
      await tmp.rename(_plan.path);
      hours = value;
      error = null;
      _schedule();
    } catch (_) {
      error = '无法保存备份计划，请检查目录权限。';
      return;
    } finally {
      busy = false;
      _notify();
    }
    if (value != 0) await check(force: true);
  }

  Future<void> check({bool force = false}) async {
    if (_closed ||
        busy ||
        !force && (hours == 0 || next != null && clock().isBefore(next!))) {
      return;
    }
    busy = true;
    _notify();
    File? temp;
    try {
      await folder.create(recursive: true);
      final data = await store.backup();
      await store.preview(data);
      var stamp = clock().microsecondsSinceEpoch;
      while (await File('${folder.path}/Agenda-auto-$stamp.agenda').exists()) {
        stamp++;
      }
      final target = '${folder.path}/Agenda-auto-$stamp.agenda';
      temp = await File('$target.tmp').create(exclusive: true);
      await temp.writeAsString(data, flush: true);
      if (await temp.readAsString() != data) {
        throw const FileSystemException('备份校验失败');
      }
      await temp.rename(target);
      temp = null;
      await _scan();
      // Only our own timestamped files are rotated, after a durable new copy.
      for (final stale in snapshots.skip(keep)) {
        await stale.delete();
      }
      await _scan();
      error = null;
    } catch (_) {
      error = '备份失败，请检查存储空间和权限后重试。';
      if (temp != null) {
        try {
          await temp.delete();
        } on FileSystemException {
          /* Ignore an incomplete temporary file. */
        }
      }
    } finally {
      busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    super.dispose();
  }
}
