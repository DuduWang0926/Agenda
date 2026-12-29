import 'dart:io';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:agenda/platform/backup_files.dart';
import 'package:agenda/domain/tasks.dart';
import 'package:agenda/storage/database.dart';
import 'package:agenda/storage/local_inbox.dart';
import 'package:agenda/ui/inbox_page.dart';
import 'package:agenda/ui/task_views.dart';
import 'package:agenda/ui/wallpaper_accent.dart';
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

  Directory testPack() {
    const installed = String.fromEnvironment('AGENDA_TEST_PACK');
    if (installed.isNotEmpty) return Directory(installed);
    final dir = Directory.systemTemp.createTempSync('agenda-style-fixture-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final manifest = <String, List<Object>>{};
    for (var i = 0; i < 9; i++) {
      final id = ['beach', 'sea', 'a', 'b', 'c', 'd', 'e', 'f', 'g'][i];
      manifest[id] = [
        i == 0
            ? '海滩'
            : i == 1
            ? '海洋'
            : id,
        'photo',
      ];
      for (final suffix in ['', '_thumb']) {
        File('${dir.path}/$id$suffix.jpg').writeAsBytesSync(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
          ),
        );
      }
    }
    for (final id in ['ga', 'gb', 'gc', 'gd', 'ge', 'gf', 'gg']) {
      manifest[id] = [
        id == 'ga' ? '蓝色渐变' : id,
        'gradient',
        0xffaaaaaa,
        0xffcccccc,
      ];
    }
    for (final id in ['white', 'la', 'lb', 'lc', 'ld', 'le', 'lf', 'lg']) {
      manifest[id] = [
        id == 'white'
            ? '白底蓝字'
            : id == 'la'
            ? '浅绿'
            : id,
        'light',
        0xffffffff,
        0xff3655b3,
      ];
    }
    File('${dir.path}/completed.wav').writeAsBytesSync(List.filled(48, 0));
    File('${dir.path}/themes.json').writeAsStringSync(jsonEncode(manifest));
    return dir;
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> show(
    WidgetTester t, {
    bool child = false,
    bool home = false,
    bool mobile = false,
    File? layout,
    bool withPack = false,
    Directory? directory,
  }) async {
    tester = t;
    now = DateTime.utc(2026, 12, 23);
    t.view.physicalSize = mobile ? const Size(360, 800) : const Size(1280, 850);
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
          if (mobile) mobileProvider.overrideWithValue(true),
          if (withPack || directory != null)
            styleDirectoryProvider.overrideWithValue(directory ?? testPack()),
          layoutFileProvider.overrideWithValue(layout),
          backupFilesProvider.overrideWithValue(MemoryFiles()),
          clockProvider.overrideWithValue(() => now),
          inboxProvider.overrideWith((ref) async => store),
        ],
        child: const AgendaApp(),
      ),
    );
    await t.pumpAndSettle();
    if (withPack) {
      await tap(find.text('设置').first);
      await tap(find.text('MSToDo Style DLC'));
      expect(find.textContaining('已启用 · 24'), findsOneWidget);
    }
    if (home) return;
    await t.tap(find.text('总任务'));
    await t.pumpAndSettle();
  }

  desktopTest('P07 手机导航、快速添加、单页详情与跨日唤醒', (t) async {
    await show(t, home: true, mobile: true);
    expect(find.text('今日日程'), findsOneWidget);
    now = now.add(const Duration(days: 1));
    expect(find.text('12月23日'), findsOneWidget);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(state);
    }
    await t.pumpAndSettle();
    expect(find.text('12月24日'), findsOneWidget);
    await tap(find.text('日历').last);
    await tap(find.text('新建日程'));
    await t.enterText(find.byType(TextFormField).first, '手机日程');
    await t.ensureVisible(find.text('30 分钟').last);
    await tap(find.text('30 分钟').last);
    await tap(find.byTooltip('选择开始时间'));
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(find.text('保存日程'));
    final saved = (await store.watchBoard().first).blocks.values.single;
    expect(saved.title, '手机日程');
    expect(
      DateTime.parse(saved.end)
          .difference(DateTime.parse(saved.start))
          .inMinutes,
      30,
    );
    await tap(find.text('快速添加'));
    await t.enterText(find.byType(TextField).last, '手机录入');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await tap(find.text('任务').last);
    await tap(find.text('手机录入'));
    expect(t.getSize(find.byKey(const ValueKey('task-panel'))).width, 360);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(find.text('更多'));
    expect(find.byType(SideNavigation), findsOneWidget);
    await tap(find.text('设置').last);
    expect(find.text('设置'), findsWidgets);
  });

  Finder detail(String text) =>
      find.descendant(of: find.byType(TaskDetail), matching: find.text(text));
  Finder input(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
  Board read() =>
      tester.widget<SideNavigation>(find.byType(SideNavigation)).board;

  desktopTest('P09 总任务保存筛选、切换和重新应用', (t) async {
    await show(t);
    await tap(find.byTooltip('组合筛选'));
    await tap(find.text('＋ 新建组合筛选'));
    await t.enterText(input('筛选名称'), '我的筛选');
    await t.enterText(input('关键词（标题、备注、标签）'), '摘要');
    await tap(find.text('保存并查看'));
    expect(find.text('我的筛选'), findsOneWidget);
    expect(find.text('整理实习材料'), findsOneWidget);
    await tap(find.byTooltip('组合筛选'));
    await tap(find.text('查看全部任务'));
    await tap(find.byTooltip('组合筛选'));
    await tap(find.text('我的筛选'));
    expect(read().filters.single.query, '摘要');
  });

  desktopTest('P09 手机附件清单与加权开关', (t) async {
    await show(t, home: true, mobile: true);
    await store.attach(root, '报告.txt', [1, 2, 3]);
    await t.pumpAndSettle();
    await tap(find.text('任务').last);
    await tap(find.text('整理实习材料').last);
    await tap(detail('附件').last);
    expect(find.text('报告.txt'), findsOneWidget);
    await tap(find.text('关闭').last);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(find.text('更多'));
    await tap(find.text('设置').last);
    await tap(find.text('按预计工时计算子任务进度'));
    await tap(find.text('保存设置'));
    expect((await store.watchBoard().first).settings.weighted, isTrue);
  });

  desktopTest('右键标星和总任务快速添加，日程面板可收起', (t) async {
    await show(t);
    await t.tap(find.text('整理实习材料'), buttons: 2);
    await t.pumpAndSettle();
    await tap(find.text('标为重要'));
    expect(read().nodes[root]!.fields.important, isTrue);
    expect(find.text('已计划'), findsNothing);
    await t.enterText(find.byType(TextField), '测试录入');
    await tap(find.byTooltip('设置截止日期'));
    await tap(find.text('确定').last);
    await tap(find.text('添加'));
    final item = read().nodes.values.singleWhere(
      (n) => n.fields.title == '测试录入',
    );
    expect(item.fields.due, '2026-12-23');
    expect(item.fields.planned, isNull);
    expect(find.byTooltip('设置截止日期'), findsOneWidget);
    await tap(find.text('我的一天').first);
    await tap(find.byTooltip('隐藏今日日程'));
    expect(find.text('今日日程'), findsNothing);
    await tap(find.byTooltip('显示今日日程'));
    expect(find.text('今日日程'), findsOneWidget);
  });

  desktopTest('星标、并排详情和快捷搜索', (t) async {
    await show(t, child: true);
    await tap(find.byTooltip('标为重要').first);
    expect(read().nodes[root]!.fields.important, isTrue);
    expect(find.text('重要'), findsNothing);
    expect(find.text('整理实习材料'), findsOneWidget);
    expect(find.text('已计划'), findsNothing);
    await tap(find.text('整理实习材料').first);
    expect(
      t.getRect(find.byType(TaskDetail)).left,
      greaterThanOrEqualTo(t.getRect(find.byType(TaskRow).first).right),
    );
    await tap(detail('添加到“我的一天”'));
    expect(read().nodes[root]!.fields.planned, '2026-12-23');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(TaskDetail), findsNothing);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyF);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(find.byTooltip('关闭搜索'), findsOneWidget);
    await t.enterText(find.byType(TextField), '摘要');
    await t.pumpAndSettle();
    expect(find.text('整理实习材料'), findsOneWidget);
  });

  desktopTest('我的一天连续缩窄再拉宽后仍可切换页面', (t) async {
    await show(t, home: true);
    t.view.devicePixelRatio = 2;
    for (final width in [2012, 1520, 1518, 1362, 1520, 2012, 1362, 2200]) {
      t.view.physicalSize = Size(width.toDouble(), 1352);
      await t.pump(const Duration(milliseconds: 16));
      expect(t.takeException(), isNull);
      expect(
        find.byType(SideNavigation),
        width < 1520 ? findsNothing : findsOneWidget,
      );
    }
    await t.pumpAndSettle();
    await tap(find.text('总任务'));
    expect(find.byType(TaskRow), findsOneWidget);
    expect(find.byType(TaskDetail), findsNothing);
  });

  desktopTest('详情从右侧滑入，保持列表宽度，蒙层与 Esc 关闭', (t) async {
    await show(t, child: true);
    t.view.physicalSize = const Size(1040, 850);
    await t.pumpAndSettle();
    final row = find.byType(TaskRow).first;
    final before = t.getRect(row);
    final panel = find.byKey(const ValueKey('task-panel'));
    await t.tap(find.text('整理实习材料').first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final moving = t.getRect(panel);
    await t.pumpAndSettle();
    final opened = t.getRect(panel);
    expect(moving.left, greaterThan(opened.left));
    expect(opened.right, 1040);
    expect(opened.height, 850);
    expect(opened.left, lessThan(before.right));
    expect(t.getRect(row), before);
    expect(detail('子项'), findsOneWidget);
    await tap(detail('子项'));
    expect(detail('总任务 / 整理实习材料 / 子项'), findsNothing);
    await tap(find.byTooltip('打开子任务：子项'));
    expect(detail('总任务 / 整理实习材料 / 子项'), findsOneWidget);
    await tap(find.byType(CloseButton).last);
    await t.tapAt(const Offset(100, 250));
    await t.pumpAndSettle();
    expect(panel, findsNothing);
    await tap(find.text('子项'));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(panel, findsNothing);
    await tap(find.text('我的一天'));
    t.view.physicalSize = const Size(640, 750);
    await t.pumpAndSettle();
    await tap(find.text('整理实习材料').first);
    expect(t.getRect(panel).right, 640);
    expect(t.getRect(panel).left, greaterThan(0));
    await tap(find.byType(CloseButton));
    expect(panel, findsNothing);
  });

  desktopTest('未安装时仅有两套基础主题，启用失败有提示', (t) async {
    final dir = Directory.systemTemp.createTempSync('agenda-no-pack-');
    addTearDown(dir.deleteSync);
    await show(t, directory: dir);
    await tap(find.byTooltip('更换背景'));
    expect(find.byTooltip('Agenda 绿'), findsOneWidget);
    expect(find.byTooltip('经典蓝'), findsOneWidget);
    expect(find.text('DLC'), findsNWidgets(24));
    expect(find.byTooltip('海滩'), findsNothing);
    await tap(find.byTooltip('关闭'));
    await tap(find.text('设置').first);
    await tap(find.text('MSToDo Style DLC'));
    expect(find.textContaining('文件缺失或无效'), findsOneWidget);
    expect(find.widgetWithText(SwitchListTile, '任务完成提示音'), findsNothing);
  });

  desktopTest('文件存在也需主动启用，关闭后扩展主题与音效均不可用', (t) async {
    await show(t, directory: testPack());
    await tap(find.text('设置').first);
    expect(find.widgetWithText(SwitchListTile, '任务完成提示音'), findsNothing);
    await t.tap(find.text('MSToDo Style DLC'));
    await t.pumpAndSettle();
    await tap(find.text('全局主题'));
    await tap(find.byTooltip('海滩'));
    expect(find.text('海滩'), findsOneWidget);
    await t.tap(find.text('MSToDo Style DLC'));
    await t.pumpAndSettle();
    expect(find.text('Agenda 绿'), findsOneWidget);
    expect(find.widgetWithText(SwitchListTile, '任务完成提示音'), findsNothing);
    await t.tap(find.text('MSToDo Style DLC'));
    await t.pumpAndSettle();
    expect(find.text('海滩'), findsOneWidget);
  });

  desktopTest('主题色板、卡片密度和日历毛玻璃', (t) async {
    await show(t, withPack: true);
    expect(t.getSize(find.byType(TaskRow).first).height, 54);
    Future<void> choose(String name) async {
      await tap(find.byTooltip('更换背景'));
      await tap(find.byTooltip(name));
    }

    await choose('Agenda 绿');
    expect(
      Theme.of(t.element(find.byType(TaskRow).first)).colorScheme.primary,
      const Color(0xff096d62),
    );
    await choose('白底蓝字');
    expect(
      Theme.of(t.element(find.byType(TaskRow).first)).colorScheme.primary,
      accent,
    );
    await tap(find.text('日历').first);
    await choose('海洋');
    expect(find.byKey(const ValueKey('calendar-glass')), findsOneWidget);
    expect(find.byType(BackdropFilter), findsWidgets);
    for (final page in ['倒数日', '统计', '设置', '已完成', '未完成存档', '历史项目', '回收站']) {
      await tap(find.text(page).first);
      await choose(page == '倒数日' ? '浅绿' : '蓝色渐变');
    }
  });

  desktopTest('总任务、归档空状态和统计卡片跟随页面主题', (t) async {
    await show(t);
    const green = Color(0xff096d62);
    Color? icon(IconData data) => t.widget<Icon>(find.byIcon(data).first).color;
    expect(icon(Icons.home_outlined), green);
    await tap(find.text('未完成存档').first);
    expect(icon(Icons.home_outlined), ink);
    expect(icon(Icons.move_to_inbox_outlined), green);
    await tap(find.text('统计').first);
    Color? metric() => t.widget<Text>(find.text('0 项').first).style?.color;
    expect(metric(), green);
    await tap(find.byTooltip('更换背景'));
    await tap(find.byTooltip('经典蓝'));
    expect(metric(), accent);
    expect(
      t.widget<ChoiceChip>(find.byType(ChoiceChip).last).checkmarkColor,
      accent,
    );
  });

  desktopTest('日历和统计的壁纸、渐变文字跟随主题色', (t) async {
    await show(t, withPack: true);
    for (final section in ['日历', '统计']) {
      await tap(find.text(section).first);
      for (final theme in ['海滩', '蓝色渐变']) {
        await tap(find.byTooltip('更换背景'));
        await tap(find.byTooltip(theme));
        final title = t
            .widget<Text>(find.byKey(const ValueKey('page-title')))
            .style!
            .color;
        expect(title, isNot(anyOf(ink, accent)));
        if (section == '统计') {
          expect(t.widget<Text>(find.text('0 项').first).style?.color, title);
        } else {
          expect(
            t
                .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '周'))
                .labelStyle
                ?.color,
            title,
          );
        }
      }
    }
  });

  if (const String.fromEnvironment('AGENDA_TEST_PACK').isNotEmpty) {
    test('真实扩展九张壁纸均可提取可读的主题色', () async {
      final dir = testPack();
      final colors = <int>{};
      for (final file in dir.listSync().whereType<File>().where(
        (f) => f.path.endsWith('_thumb.jpg'),
      )) {
        final color = await wallpaperAccent(file);
        expect(color, isNot(fallbackAccent), reason: file.path);
        expect(color.computeLuminance(), lessThanOrEqualTo(.12));
        colors.add(color.toARGB32());
      }
      expect(colors.length, greaterThanOrEqualTo(5));
    });
  }

  test('壁纸取色排除灰白像素并保留主色相和对比度', () {
    final pixels = Uint8List.fromList([
      for (var i = 0; i < 10; i++) ...[250, 250, 250, 255],
      for (var i = 0; i < 5; i++) ...[20, 210, 180, 255],
      250,
      12,
      30,
      255,
    ]);
    final color = dominantAccent(pixels);
    expect(HSLColor.fromColor(color).hue, inInclusiveRange(160, 180));
    expect(color.computeLuminance(), lessThanOrEqualTo(.12));
    expect(dominantAccent(Uint8List(4)), fallbackAccent);
  });

  desktopTest('全局渐变和壁纸同步我的一天、归档与总任务选中底色', (t) async {
    await show(t, withPack: true);
    for (final theme in ['蓝色渐变', '海滩']) {
      await tap(find.text('设置').first);
      await tap(find.text('全局主题'));
      await tap(find.byTooltip(theme));
      for (final page in ['我的一天', '未完成存档', '总任务']) {
        await tap(find.text(page).first);
        final label = find.descendant(
          of: find.byType(SideNavigation),
          matching: find.text(page),
        );
        final color = t.widget<Text>(label).style!.color!;
        expect(color, isNot(anyOf(ink, accent)));
        final tile = t.widget<Material>(
          find.ancestor(of: label, matching: find.byType(Material)).first,
        );
        expect(
          tile.color,
          Color.alphaBlend(color.withValues(alpha: .12), Colors.white),
        );
        if (page == '总任务') {
          expect(
            (t.widget<Checkbox>(find.byType(Checkbox).first).side as BorderSide)
                .color,
            color,
          );
        }
      }
    }
  });

  desktopTest('扩展图标按需加载，关闭扩展恢复原图标', (t) async {
    const channel = MethodChannel('agenda/desktop');
    final messenger = t.binding.defaultBinaryMessenger;
    final changes = <bool>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'appIcon') {
        changes.add((call.arguments as List<int>).isNotEmpty);
        return true;
      }
      return 0;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final dir = testPack();
    final tmp = Directory.systemTemp.createTempSync('agenda-icon-');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final layout = File('${tmp.path}/layout.json');
    await show(t, directory: dir, layout: layout);
    await tap(find.text('设置').first);
    final option = find.text('使用 Microsoft To Do 图标');
    expect(option, findsNothing);
    await tap(find.text('MSToDo Style DLC'));
    expect(changes, isEmpty);
    if (!File('${dir.path}/app.png').existsSync()) {
      expect(
        t
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, '使用 Microsoft To Do 图标'),
            )
            .onChanged,
        isNull,
      );
      return;
    }
    await tap(option);
    final logo = find.byKey(const ValueKey('pack-logo'));
    expect(logo, findsOneWidget);
    expect(jsonDecode(layout.readAsStringSync())['usePackIcon'], true);
    await tap(find.text('MSToDo Style DLC'));
    expect(logo, findsNothing);
    await tap(find.text('MSToDo Style DLC'));
    expect(logo, findsOneWidget);
    await tap(option);
    expect(logo, findsNothing);
    expect(changes, [true, false, true, false]);
  });

  desktopTest('统一主题、单页覆盖及全屏玻璃', (t) async {
    await show(t, withPack: true);
    await tap(find.text('设置').first);
    await tap(find.text('全局主题'));
    await tap(find.byTooltip('Agenda 绿'));
    expect(find.text('Agenda 绿'), findsOneWidget);
    await tap(find.text('日历').first);
    final glass = find.byKey(const ValueKey('calendar-glass'));
    expect(t.getRect(glass), const Rect.fromLTRB(246, 0, 1280, 850));
    await tap(find.byTooltip('更换背景'));
    await tap(find.byTooltip('海滩'));
    await tap(find.text('设置').first);
    expect(find.text('自定义'), findsOneWidget);
    await tap(find.text('总任务').first);
    expect(
      Theme.of(t.element(find.byType(TaskRow).first)).colorScheme.primary,
      const Color(0xff096d62),
    );
    await tap(find.text('统计').first);
    expect(
      t.getRect(find.byType(BackdropFilter).first),
      const Rect.fromLTRB(246, 0, 1280, 850),
    );
    await tap(find.text('日历').first);
    await tap(find.byTooltip('更换背景'));
    await tap(find.text('跟随全局主题'));
    await tap(find.text('设置').first);
    expect(find.text('Agenda 绿'), findsOneWidget);
  });

  desktopTest('背景独立保存，切换列表与恢复默认', (t) async {
    final dir = Directory.systemTemp.createTempSync('agenda-background-');
    final file = File('${dir.path}/desktop-layout.json');
    addTearDown(() {
      if (file.existsSync()) file.deleteSync();
      dir.deleteSync();
    });
    await show(t, withPack: true, layout: file);
    await tap(find.byTooltip('更换背景'));
    await tap(find.byTooltip('海滩'));
    expect(file.readAsStringSync(), contains('beach'));
    await tap(find.text('学业').first);
    await tap(find.byTooltip('更换背景'));
    await tap(find.byTooltip('经典蓝'));
    expect(file.readAsStringSync(), contains('blue'));
    expect(file.readAsStringSync(), contains('beach'));
    await tap(find.byTooltip('更换背景'));
    await tap(find.text('恢复默认背景'));
    expect(file.readAsStringSync(), isNot(contains('blue')));
    expect(file.readAsStringSync(), contains('beach'));
  });

  desktopTest('外观跟随系统，手动模式立即切换且保留主题和本机偏好', (t) async {
    final dir = Directory.systemTemp.createTempSync('agenda-mode-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final layout = File('${dir.path}/desktop-layout.json');
    final platform = t.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    await show(t, layout: layout, withPack: true);
    final selector = find.byKey(const ValueKey('appearance'));
    ThemeData theme() => Theme.of(t.element(find.byType(SideNavigation)));
    Future<void> choose(String label) async {
      await tap(selector);
      await tap(find.text(label).last);
    }

    expect(theme().brightness, Brightness.light);
    platform.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(theme().brightness, Brightness.dark);
    await tap(find.text('设置').first);
    await choose('浅色');
    expect(theme().brightness, Brightness.light);
    await choose('深色');
    platform.platformBrightnessTestValue = Brightness.light;
    await t.pumpAndSettle();
    expect(theme().brightness, Brightness.dark);
    await tap(find.text('全局主题'));
    await tap(find.byTooltip('蓝色渐变'));
    final saved = jsonDecode(layout.readAsStringSync());
    expect(saved['appearance'], 'dark');
    expect(saved['mstodoDlc'], true);
    expect(saved['globalBackground'], isNotNull);
    for (final page in ['我的一天', '总任务', '未完成存档', '日历', '统计']) {
      await tap(find.text(page).first);
      final nav = t.element(find.byType(SideNavigation));
      final primary = theme().colorScheme.primary;
      final row = Color.alphaBlend(primary.withValues(alpha: .12), nav.panel);
      double ratio(Color fg, Color bg) =>
          (fg.computeLuminance() + .05) / (bg.computeLuminance() + .05);
      expect(ratio(primary, row), greaterThan(4.5));
      expect(ratio(nav.muted, nav.panel), greaterThan(4.5));
      if (page == '总任务') {
        await tap(find.text('整理实习材料').first);
        expect(find.byType(TaskDetail), findsOneWidget);
        expect(
          Theme.of(t.element(find.byType(TaskDetail))).brightness,
          Brightness.dark,
        );
      }
    }
    await tap(find.text('设置').first);
    await choose('跟随系统');
    expect(theme().brightness, Brightness.light);
    expect(jsonDecode(layout.readAsStringSync())['appearance'], 'system');
  });

  desktopTest('启动恢复深色并适配壁纸、日历和统计玻璃背景', (t) async {
    final dir = Directory.systemTemp.createTempSync('agenda-dark-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final layout = File('${dir.path}/desktop-layout.json')
      ..writeAsStringSync(
        '{"appearance":"dark","mstodoDlc":true,"globalBackground":"beach"}',
      );
    await show(t, layout: layout, directory: testPack());
    expect(
      Theme.of(t.element(find.byType(TaskRow).first)).brightness,
      Brightness.dark,
    );
    for (final page in ['日历', '统计']) {
      await tap(find.text(page).first);
      final title = t.widget<Text>(find.byKey(const ValueKey('page-title')));
      expect(title.style!.color!.computeLuminance(), greaterThanOrEqualTo(.54));
      final glass = t.widget<Material>(
        find
            .descendant(
              of: find.byType(BackdropFilter).first,
              matching: find.byType(Material),
            )
            .first,
      );
      expect(glass.color!.computeLuminance(), lessThan(.05));
    }
  });

  desktopTest('导航栏偏好，重新挂载后保持折叠', (t) async {
    final dir = Directory.systemTemp.createTempSync('agenda-panels-');
    final file = File('${dir.path}/desktop-layout.json');
    addTearDown(() {
      if (file.existsSync()) file.deleteSync();
      dir.deleteSync();
    });
    await show(t, layout: file);
    expect(find.byType(TaskDetail), findsNothing);
    await tap(find.byTooltip('收起导航栏'));
    expect(t.getSize(find.byType(SideNavigation)).width, 64);
    expect(find.byTooltip('总任务'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          layoutFileProvider.overrideWithValue(file),
          clockProvider.overrideWithValue(() => now),
          inboxProvider.overrideWith((ref) async => store),
        ],
        child: const AgendaApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(SideNavigation)).width, 64);
    expect(find.byTooltip('总任务'), findsOneWidget);
    await tap(find.byTooltip('日历'));
    expect(find.text('新建日程'), findsOneWidget);
    await tap(find.byTooltip('学业'));
    expect(find.text('学业'), findsOneWidget);
    await tap(find.byTooltip('智能列表'));
    await tap(find.byType(CheckedPopupMenuItem<Filter>).first);
    expect(
      t.widget<Text>(find.byKey(const ValueKey('page-title'))).data,
      '今日任务',
    );
    await tap(find.byTooltip('展开导航栏'));
    await tap(find.text('总任务').first);
    expect(find.byType(TaskDetail), findsNothing);
    await tap(find.text('整理实习材料').first);
    expect(find.byType(TaskDetail), findsOneWidget);
  });

  desktopTest('勾选后提示音仅一次，中栏通知八秒内可撤销', (t) async {
    const channel = MethodChannel('agenda/desktop');
    final messenger = t.binding.defaultBinaryMessenger;
    var played = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'completed') played++;
      return call.method == 'configure' ? 0 : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await show(t, withPack: true);
    await tap(find.byType(Checkbox).first);
    expect(played, 0);
    await tap(find.text('撤销'));
    await tap(find.text('设置').first);
    await tap(find.text('任务完成提示音'));
    await tap(find.text('取消'));
    expect(
      t
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, '任务完成提示音'),
          )
          .value,
      isFalse,
    );
    await tap(find.text('任务完成提示音'));
    await tap(find.text('确认开启'));
    await tap(find.text('总任务').first);
    await store.createTask(const TaskFields('保留详情栏'));
    await t.pumpAndSettle();
    await tap(find.byType(Checkbox).last);
    expect(played, 1);
    expect(read().nodes[root]!.stage, Stage.done);
    final bar = find.byType(SnackBar);
    expect(t.widget<SnackBar>(bar).duration, const Duration(seconds: 8));
    expect(
      t.getRect(bar).left,
      greaterThanOrEqualTo(t.getRect(find.byType(SideNavigation)).right),
    );
    expect(
      t.getRect(bar).right,
      lessThanOrEqualTo(t.getRect(find.byType(Scaffold).first).right),
    );
    await t.pump(const Duration(seconds: 5));
    await tap(find.text('撤销'));
    expect(read().nodes[root]!.stage, Stage.active);
    expect(played, 1);
    await t.pump(const Duration(seconds: 9));
    await t.pumpAndSettle();
    expect(bar, findsNothing);
  });

  desktopTest('页面标题对齐，日历工具栏为时间轴保留空间', (t) async {
    await show(t, home: true);
    final heading = find.byKey(const ValueKey('page-title'));
    final origin = t.getTopLeft(heading);
    expect(origin.dx, 270);
    expect(origin.dy, lessThan(24));
    for (final width in [1600.0, 1050.0, 900.0]) {
      t.view.physicalSize = Size(width, 800);
      await t.pumpAndSettle();
      for (final name in ['总任务', '我的一天', '日历']) {
        await tap(find.text(name).first);
        expect(t.getTopLeft(heading), origin, reason: '$name @ $width');
      }
      if (width > 1000) {
        expect(t.getTopLeft(find.text('新建日程')).dy, lessThan(52));
        expect(t.getTopLeft(find.text('截止标记')).dy, lessThan(95));
      }
    }
    t.view.physicalSize = const Size(640, 700);
    await t.pumpAndSettle();
    final compact = t.getTopLeft(heading);
    await tap(find.byType(DrawerButton));
    await tap(find.text('我的一天').first);
    expect(t.getTopLeft(heading), compact);
  });

  desktopTest('底部录入按所在页面设置计划日，日历默认周视图', (t) async {
    await show(t, home: true);
    expect(find.textContaining('收件箱'), findsNothing);
    final field = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == '添加任务',
    );
    Future<TaskNode> add(String title) async {
      expect(t.getTopLeft(field).dy, greaterThan(700));
      await t.enterText(field, title);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      return read().nodes.values.singleWhere((n) => n.fields.title == title);
    }

    now = DateTime.utc(2026, 12, 23, 17);
    expect((await add('今日新任务')).fields.planned, '2026-12-24');
    expect(find.text('今日新任务'), findsOneWidget);
    await tap(find.text('总任务').first);
    expect((await add('普通任务')).fields.planned, isNull);
    expect(find.textContaining('收件箱'), findsNothing);
    await tap(find.text('学业').first);
    final item = await add('课程安排');
    expect(read().lists[item.listId]!.name, '学业');
    expect(item.fields.planned, isNull);
    await tap(find.text('日历').first);
    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '周')).selected,
      isTrue,
    );
  });

  desktopTest('详情直接修改、失焦保存、状态切换和已完成分组', (t) async {
    await show(t);
    await tap(find.text('整理实习材料').first);
    final fields = find.descendant(
      of: find.byType(TaskDetail),
      matching: find.byType(TextField),
    );
    await t.enterText(fields.first, '新版标题');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(read().nodes[root]!.fields.title, '新版标题');
    await t.enterText(fields.last, '45');
    await tap(detail('无优先级'));
    await tap(find.text('高').last);
    await tap(detail('否'));
    await tap(find.text('是').last);
    await tap(detail('未安排'));
    await tap(find.text('明天').last);
    final f = read().nodes[root]!.fields;
    expect(f.minutes, 45);
    expect(f.priority, 3);
    expect(f.important, isTrue);
    expect(f.planned, '2026-12-24');
    expect(f.notes, '**摘要**');
    await tap(detail('2026-12-23'));
    await tap(find.text('清除日期'));
    expect(read().nodes[root]!.fields.due, isNull);
    await tap(detail('未完成'));
    await tap(find.text('已完成').last);
    final header = find.text('已完成  1');
    expect(header, findsOneWidget);
    expect(find.text('新版标题'), findsNothing);
    final button = find
        .ancestor(of: header, matching: find.byType(InkWell))
        .first;
    expect(t.getSize(button).width, lessThan(140));
    expect(t.getSize(button).height, lessThan(40));
    await tap(header);
    expect(find.byType(TaskRow), findsOneWidget);
    expect(
      t.getTopLeft(find.byType(TaskRow)).dy - t.getBottomLeft(button).dy,
      8,
    );
    final check = t.widget<Checkbox>(
      find.descendant(
        of: find.byType(TaskRow),
        matching: find.byType(Checkbox),
      ),
    );
    expect(HSLColor.fromColor(check.activeColor!).saturation, lessThan(.3));
    await tap(header);
    expect(find.byType(TaskRow), findsNothing);
    await tap(header);
    await tap(find.byTooltip('撤销完成').first);
    expect(header, findsNothing);
    expect(read().isActive(read().nodes[root]!), isTrue);
  });

  desktopTest('折叠图标栏下鼠标拖动排序，卡片带圆角和柔和阴影', (t) async {
    await show(t);
    await tap(find.byTooltip('收起导航栏'));
    final a = await store.createTask(const TaskFields('下一项'));
    final b = await store.createTask(const TaskFields('第一项'));
    await t.pumpAndSettle();
    final start = t.getCenter(find.text('第一项').first);
    final mouse = await t.startGesture(start, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 350));
    await mouse.moveBy(const Offset(0, 32));
    await t.pump(const Duration(milliseconds: 250));
    final decoration =
        t
                .widget<DecoratedBox>(
                  find.byKey(const ValueKey('task-drag-preview')),
                )
                .decoration
            as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(14));
    expect(decoration.boxShadow, hasLength(2));
    for (var i = 0; i < 8; i++) {
      await mouse.moveBy(const Offset(0, 20));
      await t.pump(const Duration(milliseconds: 45));
    }
    await mouse.up();
    await t.pumpAndSettle();
    expect(read().rows().map((r) => r.node.id), [a, root, b]);
  });

  desktopTest('长按跨行排序，汇总列表跨项目排序不改变任务归属', (t) async {
    await show(t);
    final b = await store.createTask(const TaskFields('乙'));
    final a = await store.createTask(const TaskFields('甲'));
    await t.pumpAndSettle();
    final end = t.getBottomLeft(find.byType(TaskRow).last).dy;
    final start = t.getCenter(find.text('甲').first);
    final drag = await t.startGesture(start);
    await t.pump(const Duration(milliseconds: 220));
    for (var y = start.dy; y <= end + 25; y += 15) {
      await drag.moveTo(Offset(start.dx, y));
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('task-drag-preview')), findsOneWidget);
    await drag.up();
    await t.pumpAndSettle();
    expect(read().rows().map((r) => r.node.id), [b, root, a]);
    final project = read().lists.values.firstWhere((l) => l.name == '学业').id;
    final other = await store.createTask(
      const TaskFields('其他'),
      listId: project,
    );
    await t.pumpAndSettle();
    await tap(find.text('总任务').first);
    await store.placeTask(other, root, after: true);
    await t.pumpAndSettle();
    expect(read().rows().map((r) => r.node.id), [b, root, other, a]);
    expect(read().nodes[other]!.listId, project);
    await store.changeState(other, Transition.complete);
    await t.pumpAndSettle();
    expect(find.text('已完成  1'), findsOneWidget);
    await tap(find.text('学业').first);
    expect(find.text('已完成  1'), findsOneWidget);
    await store.changeState(root, Transition.complete);
    await t.pumpAndSettle();
    expect(find.text('已完成  1'), findsOneWidget);
    await tap(find.text('总任务').first);
    expect(find.text('已完成  2'), findsOneWidget);
  });

  desktopTest('子任务排序保留父级，移动父任务带上整棵子树', (t) async {
    await show(t);
    final x = await store.createTask(const TaskFields('子项一'), parentId: root);
    final y = await store.createTask(const TaskFields('子项二'), parentId: root);
    final other = await store.createTask(const TaskFields('另一任务'));
    await store.placeTask(x, y, after: false);
    await store.placeTask(root, other, after: false);
    await expectLater(store.placeTask(x, other, after: true), throwsStateError);
    await t.pumpAndSettle();
    expect(read().rows().map((r) => r.node.id), [root, x, y, other]);
    expect(read().nodes[x]!.parentId, root);
    await store.changeState(x, Transition.complete);
    await t.pumpAndSettle();
    await tap(find.text('已完成  1'));
    expect(find.text('子项一'), findsOneWidget);
  });

  desktopTest('右键添加子任务可连续输入，改名保留其他字段', (t) async {
    await show(t);
    await t.tap(find.text('整理实习材料'), buttons: 2);
    await t.pumpAndSettle();
    await tap(find.text('添加子任务'));
    final field = find.byKey(const ValueKey('new-child'));
    expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    for (final name in ['附件一', '附件二']) {
      await t.enterText(field, name);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(t.widget<TextField>(field).controller!.text, isEmpty);
      expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    }
    expect(read().children[root], hasLength(2));
    final first = read().children[root]!.firstWhere(
      (c) => c.fields.title == '附件一',
    );
    await store.edit(
      first,
      const TaskFields('附件一', notes: '留存', important: true, minutes: 15),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(ValueKey(('rename', first.id))), '资料一');
    await tap(field);
    final updated = read().nodes[first.id]!.fields;
    expect(updated.title, '资料一');
    expect(updated.notes, '留存');
    expect(updated.important, isTrue);
    expect(updated.minutes, 15);
  });

  desktopTest('详情抽屉：编辑时冲突提示不拦截，子任务折叠、移动和历史', (t) async {
    await show(t);
    await tap(find.text('整理实习材料').first);
    final field = find.byKey(const ValueKey('new-child'));
    await t.enterText(field, '核对');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    final childId = read().children[root]!.single.id;
    await tap(detail('核对'));
    await t.enterText(find.byKey(ValueKey(('rename', childId))), '核对附件');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(read().children[root]!.single.fields.title, '核对附件');
    await tap(find.byTooltip('打开子任务：核对附件'));
    await tap(detail('编辑'));
    await t.enterText(input('计划日期'), '2026-12-26');
    await t.enterText(input('截止日期'), '2026-12-25');
    await t.pumpAndSettle();
    expect(find.textContaining('晚于父任务'), findsOneWidget);
    expect(find.textContaining('计划日期晚于截止日期'), findsOneWidget);
    await tap(find.text('保存'));
    final child = read().children[root]!.single;
    expect(child.fields.planned, '2026-12-26');
    expect(detail('核对附件'), findsOneWidget);
    await tap(find.byType(CloseButton));
    await tap(find.byTooltip('折叠'));
    expect(find.text('核对附件'), findsNothing);
    await tap(find.byTooltip('展开'));
    await tap(find.text('核对附件').first);
    await tap(detail('编辑'));
    await t.enterText(input('标题'), '核对附件清单');
    await tap(find.text('保存'));
    await tap(detail('移动任务'));
    await tap(find.text('总任务').last);
    await tap(find.text('学业').last);
    await tap(find.text('移动'));
    expect(read().path(child.id), '学业 / 核对附件清单');
    await tap(detail('变更历史'));
    expect(find.textContaining('核对附件  →  核对附件清单'), findsOneWidget);
  });

  desktopTest('完成父项前提示，搜索未完成存档、恢复、删除及回收站还原', (t) async {
    await show(t, child: true);
    await t.pumpAndSettle();
    await tap(find.text('整理实习材料').first);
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
    await tap(find.text('整理实习材料').first);
    await tap(detail('恢复'));
    await tap(find.text('恢复').last);
    expect(read().rows(), hasLength(2));
    await tap(find.text('总任务').first);
    await tap(find.text('整理实习材料').first);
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
    expect(find.text('新建倒数日'), findsNothing);
    await tap(find.text('倒数日'));
    expect(find.byType(BackdropFilter), findsNothing);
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
    await tap(find.text('总任务'));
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
    await tap(find.byType(CloseButton));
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
    await tap(find.text('总任务').first);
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
    await tap(find.widgetWithText(FilterChip, '截止标记'));
    expect(find.textContaining('整理实习材料'), findsNothing);
    for (final view in ['周', '月', '日程列表', '日']) {
      await tap(find.text(view));
      expect(find.textContaining('校园开放日'), findsWidgets);
    }
    await tap(find.widgetWithText(FilterChip, '截止标记'));
    await tap(find.textContaining('整理实习材料'));
    expect(detail('整理实习材料'), findsOneWidget);
  });

  desktopTest('P04 备份预览可取消，确认覆盖才刷新首页及总任务', (t) async {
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
    await tap(find.text('日'));
    await tap(find.text('拖入任务'));
    final from = find.byKey(ValueKey('drag-$id'));
    await tap(from);
    expect(detail('练习'), findsOneWidget);
    await tap(find.byType(CloseButton));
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
    await tap(find.text('背词').first);
    await tap(detail('重复设置'));
    await t.enterText(input('总次数（含首期）'), '3');
    await tap(find.text('开始重复'));
    if (find.byType(CloseButton).evaluate().isNotEmpty) {
      await tap(find.byType(CloseButton));
    }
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
    await tap(find.text('总任务').first);
    await tap(find.text('论文').first);
    await tap(detail('记录投入'));
    await t.enterText(input('实际分钟'), '45');
    await tap(find.text('保存投入'));
    expect(read().actual(root), 45);
    await tap(detail('前置任务'));
    await tap(find.textContaining('总任务 / 作业').last);
    expect(read().waiting(root), hasLength(1));
    await tap(find.byType(CloseButton));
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
    expect(
      calls.firstWhere((call) => call.method == 'configure').arguments,
      '0Ctrl+Alt+T',
    );
    expect(
      calls.firstWhere((call) => call.method == 'appearance').arguments,
      'system',
    );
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
