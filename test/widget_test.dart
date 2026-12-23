import 'dart:async';

import 'package:agenda/domain/inbox.dart';
import 'package:agenda/domain/tasks.dart';
import 'package:agenda/ui/inbox_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class TestInbox extends Fake implements TaskStore {
  final changes = StreamController<List<InboxTask>>.broadcast();
  bool fail = false;
  Completer<void>? pending;
  int calls = 0;

  @override
  Stream<Board> watchBoard() => watchTasks().map(
    (items) => Board(
      const [Project('inbox', '收件箱', inbox: true)],
      [
        for (final t in items)
          TaskNode(
            id: t.id,
            listId: t.listId,
            fields: TaskFields(t.title),
            createdUs: t.createdAt.microsecondsSinceEpoch,
          ),
      ],
    ),
  );

  @override
  Stream<List<InboxTask>> watchTasks() async* {
    yield [];
    yield* changes.stream;
  }

  @override
  Future<void> add(TaskTitle title) async {
    calls++;
    if (fail) throw StateError('disk full');
    await pending?.future;
    changes.add([
      InboxTask(
        id: 'task-$calls',
        listId: 'inbox',
        title: title.value,
        createdAt: DateTime.utc(2026, 12, 22, 17, 20),
      ),
    ]);
  }
}

void main() {
  late TestInbox inbox;

  setUp(() => inbox = TestInbox());
  tearDown(() => inbox.changes.close());

  Future<void> show(WidgetTester tester, {bool failFirst = false}) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inboxProvider.overrideWith((ref) async {
            if (failFirst && attempts++ == 0) throw StateError('unavailable');
            return inbox;
          }),
          localTimeProvider.overrideWithValue(
            (utc) => utc.add(const Duration(hours: 8)),
          ),
        ],
        child: const AgendaApp(),
      ),
    );
    await tester.pumpAndSettle();
    if (!failFirst) {
      await tester.tap(find.text('收件箱'));
      await tester.pumpAndSettle();
    }
  }

  final field = find.byType(TextField);
  testWidgets('空白不提交，回车添加中文标题，使用注入时区，清空并更新列表', (tester) async {
    tester.view.physicalSize = const Size(900, 880);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester);
    expect(find.text('收件箱还是空的'), findsOneWidget);
    expect(find.text('待开放'), findsNothing);
    expect(find.text('统计'), findsOneWidget);
    await tester.enterText(field, '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(inbox.calls, 0);
    await tester.enterText(field, '  借阅图书  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('借阅图书'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    await tester.tap(find.text('借阅图书'));
    await tester.pumpAndSettle();
    expect(find.text('2026-12-23  01:20'), findsOneWidget);
    expect(inbox.calls, 1);
  });

  testWidgets('保存失败后保留标题，重试期间重复点击只提交一次', (tester) async {
    await show(tester);
    inbox.fail = true;
    await tester.enterText(field, '检查权限');
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    expect(find.textContaining('保存失败'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, '检查权限');
    inbox.fail = false;
    inbox.pending = Completer<void>();
    await tester.tap(find.text('重试'));
    await tester.pump();
    await tester.tap(find.text('保存中'));
    expect(inbox.calls, 2);
    inbox.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text('检查权限'), findsOneWidget);
    expect(find.textContaining('保存失败'), findsNothing);
  });

  testWidgets('初始化失败可以重新加载，在窄窗口打开导航', (tester) async {
    tester.view.physicalSize = const Size(420, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, failFirst: true);
    await tester.tap(find.text('重新加载'));
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    expect(find.text('我的一天'), findsNWidgets(2));
  });
}
