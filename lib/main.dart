import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'platform/local_store.dart';
import 'ui/inbox_page.dart';

void main() {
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
      ],
      child: const AgendaApp(),
    ),
  );
}
