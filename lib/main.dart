import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'platform/local_store.dart';
import 'ui/inbox_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  File? layout;
  try {
    layout = await desktopLayoutFile();
  } catch (_) {
    /* Layout storage is optional. */
  }
  runApp(
    ProviderScope(
      overrides: [
        inboxProvider.overrideWith((ref) async {
          final inbox = await openLocalInbox();
          if (ref.mounted) {
            ref.onDispose(inbox.db.close);
          } else {
            await inbox.db.close();
          }
          return inbox;
        }),
        localTimeProvider.overrideWithValue(deviceTime),
        layoutFileProvider.overrideWithValue(layout),
      ],
      child: const AgendaApp(),
    ),
  );
}
