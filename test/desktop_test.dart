import 'package:flutter/services.dart';
import 'package:agenda/platform/backup_files.dart';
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

class MemoryFiles extends Fake implements BackupFiles {
  String? content;
  @override
  Future<String?> save(String name, String data) async {
    content = data;
    return name;
  }

  @override
  Future<({String name, String data})?> open() async =>
      (name: 'copy.agenda', data: content!);
}

void main() {
  setUpAll(tz.initializeTimeZones);
  late LocalInbox store;
  late String root;
  late WidgetTester tester;
  late DateTime now;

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

  Future<void> show(
    WidgetTester t, {
    bool child = false,
    bool home = false,
  }) async {
    tester = t;
    now = DateTime.utc(2026, 12, 23);
    t.view.physicalSize = const Size(1280, 850);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = AgendaDatabase(NativeDatabase.memory());
    var seq = 0;
    store = LocalInbox(db, now: () => now, newId: () => 'id-${seq++}');
    await store.initialize();
    if (home) {
      await store.configure(const DaySettings(zone: 'Asia/Shanghai'));
    }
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
        overrides: [
          backupFilesProvider.overrideWithValue(MemoryFiles()),
          clockProvider.overrideWithValue(() => now),
          inboxProvider.overrideWith((ref) async => store),
        ],
        child: const AgendaApp(),
      ),
    );
    await t.pumpAndSettle();
    if (home) return;
    await t.tap(find.text('收件箱'));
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

  desktopTest('P03 首页加入今天、移回、完成同步和跨日刷新', (t) async {
    await show(t, home: true);
    expect(find.text('今日截止 · 仅日期  ·  1'), findsOneWidget);
    await tap(find.byTooltip('操作：整理实习材料'));
    await tap(find.text('加入今天'));
    expect(find.text('整理实习材料'), findsNWidgets(2));
    expect(find.text('待处理 1 项'), findsOneWidget);
    await tap(find.byTooltip('操作：整理实习材料').first);
    await tap(find.text('移回总任务'));
    expect(find.text('整理实习材料'), findsOneWidget);
    expect(read().nodes[root]!.fields.due, '2026-12-23');
    now = DateTime.utc(2026, 12, 23, 16);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('逾期  ·  1'), findsOneWidget);
    await tap(find.byTooltip('操作：整理实习材料'));
    await tap(find.text('加入今天'));
    await tap(find.byType(Checkbox).last);
    expect(find.text('整理实习材料'), findsNothing);
    expect(find.text('待处理 0 项'), findsOneWidget);
    expect(find.text('今日已完成 1 项'), findsOneWidget);
    await tap(find.text('总任务'));
    expect(find.byType(TaskRow), findsNothing);
  });
  desktopTest('P03 半年后的考试、倒数日归档和周月切换', (t) async {
    await show(t, home: true);
    await tap(find.text('倒数日'));
    await tap(find.text('新建倒数日'));
    await t.enterText(input('名称'), '期末考试');
    await t.enterText(input('目标日期'), '2027-06-23');
    await tap(find.text('保存'));
    await tap(find.text('我的一天'));
    expect(find.text('期末考试'), findsOneWidget);
    await tap(find.byTooltip('归档倒数日'));
    expect(find.text('期末考试'), findsNothing);
    await tap(find.text('倒数日'));
    await tap(find.byTooltip('恢复倒数日'));
    await tap(find.text('智能列表'));
    await tap(find.text('周计划'));
    await tap(find.byTooltip('下一周期'));
    expect(find.text('2026-12-28 — 2027-01-03'), findsOneWidget);
    await tap(find.text('月计划'));
    await tap(find.byTooltip('下一周期'));
    expect(find.text('2027 年 1 月'), findsOneWidget);
  });

  desktopTest('P03 设置窗口独立生效、当前页面越过截止点自动更新', (t) async {
    await show(t, home: true);
    await store.createTask(
      const TaskFields('下周', planned: '2026-12-28', due: '2026-12-28'),
    );
    await store.createTask(
      const TaskFields(
        '早课',
        due: '2026-12-23',
        dueTime: '08:00',
        zone: 'Asia/Shanghai',
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('今日截止 · 指定时刻  ·  1'), findsOneWidget);
    now = now.add(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('逾期  ·  1'), findsOneWidget);
    await tap(find.text('设置'));
    await t.enterText(input('临近开始（天）'), '4');
    await tap(find.text('保存设置'));
    await tap(find.text('我的一天'));
    expect(find.text('临近开始  ·  0'), findsOneWidget);
    expect(find.text('临近截止  ·  1'), findsOneWidget);
    await tap(find.text('总任务'));
    await tap(find.byTooltip('操作：下周'));
    await tap(find.text('标记完成').last);
    await tap(find.text('我的一天'));
    expect(find.text('临近截止  ·  0'), findsOneWidget);
    expect(find.text('今日已完成 1 项'), findsOneWidget);
  });

  desktopTest('P04 T06 从子任务详情排两段，日历返回任务，删一段两处同步', (t) async {
    await show(t, child: true, home: true);
    await tap(find.text('收件箱'));
    await tap(find.text('子项').first);
    for (final hour in ['09', '11']) {
      await tap(detail('添加排期'));
      await t.enterText(input('日程标题'), '阅读$hour');
      await t.enterText(input('开始'), '2026-12-23 $hour:00');
      await t.enterText(input('结束'), '2026-12-23 $hour:45');
      await tap(find.text('保存日程'));
    }
    final child = read().children[root]!.single;
    expect(read().linked(child.id), hasLength(2));
    await tap(find.text('日历').first);
    expect(find.textContaining('截止  整理实习材料'), findsOneWidget);
    await tap(find.textContaining('阅读09'));
    await tap(find.text('打开关联任务'));
    expect(detail('子项'), findsOneWidget);
    await tap(find.byType(CloseButton));
    await tap(find.textContaining('阅读09'));
    await tap(find.text('删除日程'));
    await tap(find.text('删除'));
    expect(find.textContaining('阅读09'), findsNothing);
    expect(read().linked(child.id).single.title, '阅读11');
    await tap(find.text('我的一天'));
    expect(find.textContaining('阅读11'), findsOneWidget);
    await tap(find.text('收件箱').first);
    await tap(find.text('子项').first);
    expect(find.textContaining('阅读09'), findsNothing);
    expect(find.textContaining('阅读11'), findsOneWidget);
  });
  desktopTest('P04 日历四视图、全天日程、日历显隐与截止标记', (t) async {
    await show(t, home: true);
    await tap(find.text('日历').first);
    await tap(find.text('新建日程'));
    await t.enterText(input('日程标题'), '校园开放日');
    await tap(find.text('全天').last);
    await tap(find.text('保存日程'));
    expect(find.textContaining('校园开放日'), findsOneWidget);
    await tap(find.text('个人'));
    expect(find.textContaining('校园开放日'), findsNothing);
    await tap(find.text('个人'));
    await tap(find.text('截止标记'));
    expect(find.textContaining('整理实习材料'), findsNothing);
    for (final view in ['周', '月', '日程列表', '日']) {
      await tap(find.text(view));
      expect(find.textContaining('校园开放日'), findsWidgets);
    }
    await tap(find.text('截止标记'));
    await tap(find.textContaining('整理实习材料'));
    expect(detail('整理实习材料'), findsOneWidget);
  });

  desktopTest('P04 备份预览可取消，确认覆盖才刷新首页及收件箱', (t) async {
    await show(t, home: true);
    await tap(find.text('设置'));
    await tap(find.text('保存完整备份'));
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await store.createTask(const TaskFields('临时记录'));
    await t.pumpAndSettle();
    await tap(find.text('预览并恢复'));
    expect(find.text('恢复预览'), findsOneWidget);
    await tap(find.text('取消'));
    expect(read().nodes, hasLength(2));
    await tap(find.text('预览并恢复'));
    await tap(find.text('确认覆盖恢复'));
    expect(find.text('今日日程'), findsOneWidget);
    expect(read().nodes, hasLength(1));
    expect(read().nodes[root]!.fields.title, '整理实习材料');
  });

  desktopTest('P05 侧栏拖入子项、估时、移动及拉伸', (t) async {
    await show(t, home: true);
    final id = await store.createTask(
      const TaskFields('练习', minutes: 45),
      parentId: root,
    );
    await t.pumpAndSettle();
    await tap(find.text('日历').first);
    await tap(find.text('拖入任务'));
    final from = find.byKey(ValueKey('drag-$id'));
    final dest = t.getCenter(find.text('09:00').last) + const Offset(150, 0);
    await t.drag(from, dest - t.getCenter(from));
    await t.pumpAndSettle();
    await tap(find.text('保存日程'));
    final e = read().linked(id).single;
    expect(e.finishes.difference(e.begins).inMinutes, 45);
    expect(read().nodes[id]!.fields.planned, '2026-12-23');
    await t.drag(find.byKey(ValueKey('move-${e.id}')), const Offset(0, 60));
    await t.pumpAndSettle();
    final moved = read().linked(id).single;
    expect(moved.begins.isAfter(e.begins), isTrue);
    await t.drag(find.byKey(ValueKey('resize-${e.id}')), const Offset(0, 60));
    await t.pumpAndSettle();
    expect(read().linked(id).single.finishes.isAfter(moved.finishes), isTrue);
    await tap(find.text('ICS 与系列'));
    expect(find.text('打开 ICS 预览'), findsOneWidget);
  });
  desktopTest('P05 任务重复与首页折叠', (t) async {
    await show(t);
    await store.edit(
      read().nodes[root]!,
      const TaskFields('背词', planned: '2026-12-22'),
    );
    await t.pumpAndSettle();
    await tap(detail('重复设置'));
    await t.enterText(input('总次数（含首期）'), '3');
    await tap(find.text('开始重复'));
    await tap(find.text('我的一天'));
    await tap(find.textContaining('今日 1 次，往期 1 次'));
    expect(find.text('背词'), findsWidgets);
  });

  desktopTest('P06 首页超量、手动改期入口、容量、工时和下周排期', (t) async {
    await show(t, home: true);
    await store.edit(
      read().nodes[root]!,
      const TaskFields(
        '论文',
        planned: '2026-12-23',
        minutes: 240,
        due: '2026-12-28',
      ),
    );
    await store.saveBlock(
      Block(
        '写作',
        '2026-12-23 10:00',
        '2026-12-23 12:00',
        zone: 'Asia/Shanghai',
        taskId: root,
      ),
    );
    await store.createTask(
      const TaskFields('作业', planned: '2026-12-23', minutes: 180),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('预计专注 5 小时 / 容量 4 小时 30 分钟'), findsOneWidget);
    await tap(find.textContaining('超出 30 分钟'));
    await tap(find.textContaining('作业 · 3 小时'));
    await tap(find.text('取消'));
    expect(read().nodes[root]!.fields.planned, '2026-12-23');
    await tap(find.text('收件箱').first);
    await tap(find.text('论文').first);
    await tap(detail('记录投入'));
    await t.enterText(input('实际分钟'), '45');
    await tap(find.text('保存投入'));
    expect(read().actual(root), 45);
    await tap(detail('前置任务'));
    await tap(find.textContaining('收件箱 / 作业').last);
    expect(read().waiting(root), hasLength(1));
    await tap(find.text('统计'));
    expect(find.textContaining('45 分钟 · 100%'), findsOneWidget);
    await tap(find.text('日回顾'));
    expect(find.text('2 小时'), findsWidgets);
    await tap(find.text('周回顾'));
    await tap(find.text('排到下周').first);
    expect(
      t.widget<TextField>(input('开始')).controller!.text,
      '2026-12-28 09:00',
    );
    await tap(find.text('取消'));
    await tap(find.text('设置'));
    await tap(find.text('调整执行设置'));
    await t.enterText(input('每日专注容量（分钟）'), '300');
    await tap(find.text('保存执行设置'));
    expect(read().routine.capacity, 300);
  });
  desktopTest('P06 快捷录入、权限提示、系统通知和稍后提醒', (t) async {
    const channel = MethodChannel('agenda/desktop');
    final messenger = t.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'configure' ? 2 : true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await show(t, home: true);
    expect(calls.first.arguments, '0Ctrl+Alt+T');
    final captured = messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall('capture')),
      (_) {},
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, '快捷输入');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await captured;
    expect(
      read().nodes.values.any(
        (n) => n.fields.title == '快捷输入' && n.listId == read().inbox.id,
      ),
      isTrue,
    );
    await store.setRoutine(
      const Routine(enabled: true, key: 'Ctrl+Shift+F', clock: '08:01'),
    );
    await t.pumpAndSettle();
    expect(calls.last.arguments, '1Ctrl+Shift+F');
    expect(find.textContaining('系统通知可能受限'), findsWidgets);
    now = now.add(const Duration(minutes: 1));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(calls.last.method, 'notify');
    await tap(find.byTooltip('提醒中心'));
    await tap(find.byTooltip('稍后或关闭'));
    await tap(find.text('5 分钟后提醒'));
    await tap(find.text('返回'));
    now = now.add(const Duration(minutes: 5));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.method == 'notify'), hasLength(2));
  });
}
