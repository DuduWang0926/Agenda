import 'dart:async';

import 'package:agenda/storage/local_inbox.dart';

import 'dart:convert';

import 'package:agenda/platform/lan_sync.dart';
import 'package:agenda/platform/backup_files.dart';
import 'package:material_ui/material_ui.dart';

import 'fixture.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final label = ValueNotifier('P09 vivo');
  void report(String v) {
    debugPrint('P09 $v');
    label.value = v;
  }

  final s = await fixture(3);
  Future<void> picker() async {
    try {
      final file = await androidChannel.invokeMapMethod<String, dynamic>(
        'openAttachment',
      );
      if (file == null) return;
      if (file['name'] != 'P09-check-7291.txt') {
        report('Wrong file');
        return;
      }
      final id = await s.attach(
        (await s.watchBoard().first).nodes.keys.first,
        file['name'],
        file['bytes'],
      );
      final data = await s.readAttachment(id);
      final dest = await androidChannel.invokeMethod<String>('saveAttachment', {
        'name': 'P09-copy-7291.txt',
        'text': base64Encode(data),
      });
      if (dest != null) {
        await s.detach(id);
        report('Saved ${data.length} bytes, detached');
      }
    } catch (e) {
      report('Picker error $e');
    }
  }

  final target = Completer<String>();
  runApp(
    MaterialApp(
      initialRoute: '/',
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder(
                valueListenable: label,
                builder: (_, v, child) => Text(v),
              ),
              TextField(
                onSubmitted: (v) {
                  if (!target.isCompleted) target.complete(v);
                },
                decoration: const InputDecoration(labelText: 'P09 IP/PIN'),
              ),
              ElevatedButton(
                onPressed: picker,
                child: const Text('P09 file test'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  final parts = (await target.future).split('/');
  if (parts.length != 3) return;
  final l = LanSync(s, host: false);
  l.addListener(() {
    if (l.code != null) report('confirm ${l.code}');
  });
  try {
    await l.pair('agenda1 ${parts[1]} ${parts[2]}');
    if (l.peer == null) throw StateError('${l.error}');
    for (var i = 0; i < 4; i++) {
      while (l.busy) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      report(
        'Round $i files ${(await s.watchBoard().first).attachments.length} error ${l.error}',
      );
      if (i < 3) await l.sync();
    }
    await verify(s);
    report('PASS vivo 4 files 20 MiB');
  } catch (e) {
    report('FAIL $e');
  } finally {
    l.dispose();
  }
}
