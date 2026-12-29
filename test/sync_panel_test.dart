import 'package:agenda/platform/lan_sync.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:agenda/ui/sync_panel.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final host in [true, false]) {
    testWidgets('同步设置 ${host ? "Windows" : "Android 360"}', (tester) async {
      tester.view.physicalSize = Size(host ? 900 : 360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AgendaDatabase(NativeDatabase.memory());
      final local = LocalInbox(db, now: DateTime.now, newId: () => 'test');
      final s = LanSync(local, host: host, automatic: false);
      addTearDown(() async {
        s.dispose();
        await db.close();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: SyncPanel(s))),
        ),
      );
      expect(find.text('局域网同步'), findsOneWidget);
      if (host) {
        expect(find.text('配对手机'), findsOneWidget);
      } else {
        expect(find.text('扫码配对电脑'), findsOneWidget);
        await tester.tap(find.text('手动连接'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, '127.0.0.1');
        await tester.enterText(find.byType(TextField).last, 'invalid');
        await tester.tap(find.text('连接此地址'));
        await tester.pumpAndSettle();
        expect(find.textContaining('请检查局域网'), findsOneWidget);
      }
    });
  }
}
