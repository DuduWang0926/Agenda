import 'dart:async';

import 'package:agenda/domain/tasks.dart';
import 'package:agenda/platform/lan_sync.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:agenda/ui/sync_panel.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  final s = LocalInbox(
    AgendaDatabase(NativeDatabase.memory()),
    now: DateTime.now,
    newId: const Uuid().v4,
  );
  await s.initialize();
  await s.createTask(const TaskFields('P08-vivo'));
  LanSync client() => LanSync(s, host: false);
  final current = ValueNotifier(client());
  final label = ValueNotifier('P08 · 隔离测试');
  void report(String text) {
    label.value = '${label.value}\n$text';
    debugPrint('P08 $text');
  }

  runApp(
    MaterialApp(
      initialRoute: '/',
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ValueListenableBuilder(
                  valueListenable: label,
                  builder: (_, text, child) => Text(text),
                ),
                ValueListenableBuilder(
                  valueListenable: current,
                  builder: (_, l, child) => SyncPanel(l, key: ObjectKey(l)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  var l = current.value;
  l.addListener(() {
    if (l.code != null) debugPrint('P08 confirm ${l.code}');
    if (l.error != null) debugPrint('P08 error ${l.error}');
  });
  // The isolated package accepts a public endpoint per launch, avoiding
  // an APK rebuild every time the in-memory PC generates a new certificate.
  final parts = binding.platformDispatcher.defaultRouteName.split('/');
  final ip = parts.length == 3 ? parts[1] : const String.fromEnvironment('IP');
  final pin = parts.length == 3
      ? parts[2]
      : const String.fromEnvironment('PIN');
  if (ip.isNotEmpty && pin.isNotEmpty) await l.pair('agenda1 $ip $pin');
  Future<void> wait(int seconds) =>
      Future<void>.delayed(Duration(seconds: seconds));
  Future<Board> board() => s.watchBoard().first;
  for (var i = 0; i < 480 && (l.last == null || l.busy); i++) {
    await wait(1);
  }
  final initial = await board();
  if (initial.nodes.length != 2 || l.last == null) {
    report('FAIL baseline');
    return;
  }
  final target = initial.nodes.values.singleWhere(
    (n) => n.fields.title == 'P08-PC',
  );
  final endpoint = l.address!;
  report('BASELINE 2 · $endpoint');
  await wait(2);
  await s.edit(target, const TaskFields('P08-PC', notes: 'vivo offline'));
  await l.sync();
  if (l.error == null) {
    report('FAIL interruption not observed');
    return;
  }
  report('OFFLINE pending=${l.pending}');
  await wait(6);
  // Force a fresh discovery on the isolated database only.
  l.dispose();
  await s.db.customStatement(
    r"UPDATE lan_identity SET config=json_set(config,'$.address','127.0.0.1')",
  );
  l = current.value = client();
  await l.load();
  for (var i = 0; i < 8 && (l.address != endpoint || l.busy); i++) {
    await wait(1);
  }
  if (l.address == endpoint && l.error == null) {
    report('UDP rediscovered $endpoint');
  } else {
    report('UDP unavailable, manual retry ${l.error}');
    await l.sync(ip: endpoint);
  }
  await l.sync();
  final merged = await board();
  final f = merged.nodes[target.id]!.fields;
  if (l.error != null ||
      merged.nodes.length != 2 ||
      f.notes != 'vivo offline' ||
      f.due != '2027-01-15') {
    report('FAIL T07 ${l.error}');
    return;
  }
  report('T07 merged twice · 2');
  await s.createTask(
    TaskFields(l.address == endpoint ? 'P08-confirm' : 'unexpected endpoint'),
  );
  await l.sync();
  if (l.error != null) {
    report('FAIL ack ${l.error}');
    return;
  }
  final victim = merged.nodes.values.singleWhere(
    (n) => n.fields.title == 'P08-vivo',
  );
  await s.edit(
    merged.nodes[target.id]!,
    const TaskFields('phone title', due: '2027-01-15', notes: 'vivo offline'),
  );
  await s.edit(victim, const TaskFields('P08-vivo', notes: 'edited on phone'));
  await wait(2);
  await l.sync();
  if (l.error == null || !l.error!.contains('冲突')) {
    report('FAIL expected conflicts: ${l.error}');
    return;
  }
  report('CONFLICT ${l.error}');
  await wait(2);
  await l.sync();
  await l.sync();
  final resolved = await board();
  if (l.error != null ||
      resolved.nodes.length != 3 ||
      resolved.nodes[target.id]!.fields.title != 'phone title' ||
      resolved.nodes[victim.id]!.stage != Stage.trash) {
    report('FAIL conflict resolution ${l.error}');
    return;
  }
  report('PASS title + deletion after replay');
  await s.createTask(const TaskFields('phone verified'));
  await l.sync();
  await wait(3);
  await s.createTask(const TaskFields('blocked'));
  await l.sync();
  report('AFTER REVOKE ${l.error ?? "FAIL: still connected"}');
  await l.unlink(remote: false);
}
