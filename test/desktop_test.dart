import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:agenda/ui/inbox_page.dart';
import 'package:agenda/ui/task_views.dart';
import 'package:agenda/ui/navigation.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() {
  setUpAll(tz.initializeTimeZones);
  late LocalInbox store;
  late String root;
  late WidgetTester tester;

  void desktopTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (t) async {
      try {
        await body(t);
      } finally {
        // Dispose listeners and close Drift while the widget test clock is still active.
        await t.pumpWidget(const SizedBox());
        await t.pumpAndSettle();
        await store.db.close();
      }
    });
  }

  Future<void> show(WidgetTester t, {bool child = false}) async {
    tester = t;
    t.view.physicalSize = const Size(1280, 850);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = AgendaDatabase(NativeDatabase.memory());
    var seq = 0;
    store = LocalInbox(
      db,
      now: () => DateTime.utc(2026, 12, 23),
      newId: () => 'id-${seq++}',
    );
    await store.initialize();
    root = await store.createTask(
      const TaskFields(
        '整理实习材料',
        notes: '**摘要**',
        due: '2026-12-23',
        tags: '实习',
      ),
    );
    if (child) await store.createTask(const TaskFields('子项'), parentId: root);
    await store.createList('学业');
    await t.pumpWidget(
      ProviderScope(
        overrides: [inboxProvider.overrideWith((ref) async => store)],
        child: const AgendaApp(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder detail(String text) =>
      find.descendant(of: find.byType(TaskDetail), matching: find.text(text));
  Finder input(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
  Board read() =>
      tester.widget<SideNavigation>(find.byType(SideNavigation)).board;

  desktopTest('桌面三栏：编辑时冲突提示不拦截，子任务折叠、移动和历史', (t) async {
    await show(t);
    expect(find.byType(TaskDetail), findsOneWidget);
    await tap(detail('添加子任务'));
    await t.enterText(input('标题'), '核对附件');
    await t.enterText(input('计划日期'), '2026-12-26');
    await t.enterText(input('截止日期'), '2026-12-25');
    await t.pumpAndSettle();
    expect(find.textContaining('晚于父任务'), findsOneWidget);
    expect(find.textContaining('计划日期晚于截止日期'), findsOneWidget);
    await tap(find.text('保存'));
    final child = read().children[root]!.single;
    expect(child.fields.planned, '2026-12-26');
    expect(find.text('收件箱 / 整理实习材料 / 核对附件'), findsOneWidget);
    await tap(find.byTooltip('折叠'));
    expect(find.text('核对附件'), findsNothing);
    await tap(find.byTooltip('展开'));
    await tap(find.text('核对附件').first);
    await tap(detail('编辑'));
    await t.enterText(input('标题'), '核对附件清单');
    await tap(find.text('保存'));
    await tap(detail('移动任务'));
    await tap(find.text('收件箱').last);
    await tap(find.text('学业').last);
    await tap(find.text('移动'));
    expect(read().path(child.id), '学业 / 核对附件清单');
    await tap(detail('变更历史'));
    expect(find.textContaining('核对附件  →  核对附件清单'), findsOneWidget);
  });

  desktopTest('完成父项前提示，搜索未完成存档、恢复、删除及回收站还原', (t) async {
    await show(t, child: true);
    await t.pumpAndSettle();
    await tap(detail('标记完成'));
    expect(find.text('仅完成父任务'), findsOneWidget);
    await tap(find.text('取消'));
    await tap(detail('未完成存档'));
    await tap(find.text('存档'));
    expect(read().rows().single.node.fields.title, '子项');
    await tap(find.text('未完成存档').first);
    await tap(find.byTooltip('搜索'));
    await t.enterText(find.byType(TextField), '摘要');
    await t.pumpAndSettle();
    await tap(detail('恢复'));
    await tap(find.text('恢复').last);
    expect(read().rows(), hasLength(2));
    await tap(find.text('收件箱').first);
    await tap(detail('移入回收站'));
    await tap(find.text('移入回收站').last);
    await tap(find.text('回收站').first);
    expect(read().rows(stage: Stage.trash), hasLength(2));
    await tap(find.text('整理实习材料').first);
    await tap(detail('恢复'));
    expect(read().rows(), hasLength(2));
  });

  desktopTest('创建、归档和恢复普通列表', (t) async {
    await show(t);
    await tap(find.byTooltip('新建列表'));
    await t.enterText(input('列表名称'), '课外');
    await tap(find.text('保存'));
    await tap(find.byTooltip('管理课外'));
    await tap(find.text('归档列表'));
    await tap(find.text('归档'));
    expect(read().lists.values.last.archived, isTrue);
    await tap(find.text('恢复列表'));
    expect(read().lists.values.last.archived, isFalse);
  });
}
