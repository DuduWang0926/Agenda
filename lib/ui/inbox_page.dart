import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart' show DelayedMultiDragGestureRecognizer;
import 'package:flutter/services.dart'
    show
        LogicalKeyboardKey,
        MethodChannel,
        MissingPluginException,
        PlatformException;

import 'package:file_selector/file_selector.dart';

import '../domain/ics.dart';
import '../platform/feeds.dart';
import '../platform/style_pack.dart';

import 'dart:math' as math;

import '../platform/backup_files.dart';
import '../platform/auto_backup.dart';
import '../platform/lan_sync.dart';
import '../storage/local_inbox.dart';
import 'sync_panel.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/inbox.dart';
import '../domain/tasks.dart';
import 'composer.dart';
import 'dialogs.dart';
import 'editor.dart';
import 'navigation.dart';
import 'task_views.dart';
import 'wallpaper_accent.dart';

part 'mobile.dart';
part 'advanced.dart';
part 'actions.dart';
part 'dashboard.dart';
part 'backgrounds.dart';
part 'day_forms.dart';
part 'calendar_view.dart';
part 'schedule_forms.dart';
part 'backup.dart';
part 'repeat_panel.dart';
part 'execution.dart';
part 'review.dart';

final mobileProvider = Provider<bool>((_) => Platform.isAndroid);
final styleDirectoryProvider = Provider<Directory>((_) => StylePack.location);
final layoutFileProvider = Provider<File?>((_) => null);
final backupFilesProvider = Provider<BackupFiles>((_) => const BackupFiles());
final clockProvider = Provider<Clock>((_) => DateTime.now);

final inboxProvider = FutureProvider<TaskStore>(
  (ref) => throw UnimplementedError(),
  retry: (_, _) => null,
);
final localTimeProvider = Provider<LocalTime>(
  (ref) =>
      (utc) => utc.toLocal(),
);
final _boardProvider = StreamProvider<Board>((ref) async* {
  final store = await ref.watch(inboxProvider.future);
  yield* store.watchBoard();
}, retry: (_, _) => null);

final _layoutSettings = Provider<Map<String, dynamic>>((ref) {
  final file = ref.watch(layoutFileProvider);
  try {
    if (file != null && file.existsSync()) {
      final values = jsonDecode(file.readAsStringSync());
      if (values is Map<String, dynamic>) return values;
    }
  } on FileSystemException {
    return {};
  } on FormatException {
    return {};
  }
  return {};
});

final _appearance = NotifierProvider<_Appearance, ThemeMode>(_Appearance.new);

class _Appearance extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => switch (ref.watch(_layoutSettings)['appearance']) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    _ => ThemeMode.system,
  };
  void select(ThemeMode mode) => state = mode;
}

class AgendaApp extends ConsumerWidget {
  const AgendaApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Agenda',
    debugShowCheckedModeBanner: false,
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    themeMode: ref.watch(_appearance),
    theme: agendaTheme(Brightness.light),
    darkTheme: agendaTheme(Brightness.dark),
    themeAnimationDuration: Duration.zero,
    home: const _Home(),
  );
}

class _Home extends ConsumerWidget {
  const _Home();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_boardProvider);
    return data.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('无法读取任务，请检查本地数据目录和访问权限。'),
                const SizedBox(height: 12),
                SelectableText(e.toString(), style: context.small),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(inboxProvider),
                  child: const Text('重新加载'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (board) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(
            MediaQuery.textScalerOf(context).scale(14) /
                14 *
                board.settings.scale /
                100,
          ),
        ),
        child: _Workspace(
          styleDirectory: ref.watch(styleDirectoryProvider),
          layoutFile: ref.watch(layoutFileProvider),
          board: board,
          store: ref.watch(inboxProvider).requireValue,
          clock: ref.watch(clockProvider),
          files: ref.watch(backupFilesProvider),
          local: ref.watch(localTimeProvider),
        ),
      ),
    );
  }
}

class _Workspace extends ConsumerStatefulWidget {
  const _Workspace({
    required this.styleDirectory,
    required this.layoutFile,
    required this.board,
    required this.store,
    required this.local,
    required this.clock,
    required this.files,
  });
  final Directory styleDirectory;
  final File? layoutFile;
  final Board board;
  final TaskStore store;
  final LocalTime local;
  final Clock clock;
  final BackupFiles files;
  @override
  ConsumerState<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends ConsumerState<_Workspace>
    with WidgetsBindingObserver {
  late final bool mobile = ref.read(mobileProvider);
  LanSync? lan;
  AutoBackup? autoBackup;
  final notices = GlobalKey<ScaffoldMessengerState>();
  bool navCompact = false, completionSound = false;

  bool usePackIcon = false, iconError = false;
  StylePack? pack;
  final photoAccents = <String, Color>{};
  bool packError = false;
  String? globalBackground;
  final backgrounds = <String, String>{};
  void restorePanels() {
    final values = ref.read(_layoutSettings);
    if (values['mstodoDlc'] == true) {
      pack = StylePack.load(widget.styleDirectory);
      packError = pack == null;
    }
    final global = values['globalBackground'];
    if (global is String) {
      globalBackground = global;
    }
    final saved = values['backgrounds'];
    if (saved is Map) {
      for (final entry in saved.entries) {
        if (entry.key is String && entry.value is String) {
          backgrounds[entry.key] = entry.value;
        }
      }
    }
    usePackIcon = values['usePackIcon'] == true;
    completionSound = values['completionSound'] == true;
    navCompact = values['navHidden'] == true;
  }

  Future<void> syncAppearance(ThemeMode mode) async {
    try {
      await desktop.invokeMethod<void>('appearance', mode.name);
    } on MissingPluginException {
      // Older runners and widget tests have no native frame control.
    } on PlatformException {
      // The client area still follows the requested mode.
    }
  }

  void toggleNavigation() {
    setState(() => navCompact = !navCompact);
    savePreferences();
  }

  void savePreferences() {
    try {
      widget.layoutFile?.writeAsStringSync(
        jsonEncode({
          'appearance': ref.read(_appearance).name,
          'mstodoDlc': pack != null,
          'globalBackground': globalBackground,
          'backgrounds': backgrounds,
          'navHidden': navCompact,
          'usePackIcon': usePackIcon,
          'completionSound': completionSound,
        }),
      );
    } on FileSystemException {
      notify('无法保存本机偏好，本次仍可使用');
    }
  }

  final expandedDone = <String?>{};
  late Timer timer;
  static const desktop = MethodChannel('agenda/desktop');
  int desktopStatus = 0;
  DateTime? lastShown;
  bool capturing = false, delivering = false;
  final delivered = <AlertItem>[];
  List<AlertItem> pending = [];
  void repaint() => setState(() {});
  @override
  void didUpdateWidget(covariant _Workspace old) {
    super.didUpdateWidget(old);
    if (old.board != board) {
      if (docked != null && board.nodes[docked!.$1]?.stage != docked!.$2) {
        docked = null;
      }
      pending = DayView(board, widget.clock()).alerts;
      final r = board.routine, before = old.board.routine;
      if (mobile) syncAndroid(request: r.enabled && !before.enabled);
      if (!mobile && (r.key != before.key || r.enabled != before.enabled)) {
        configureDesktop();
      }
      if (!r.enabled) delivered.clear();
    }
  }

  final refreshing = <String>{};
  DateTime? checked;
  final openSeries = <String>{};
  void toggleSeries(String id) => setState(() {
    if (!openSeries.add(id)) openSeries.remove(id);
  });
  late DayView day;
  int offset = 0;
  LocalTime get local =>
      board.settings.zone.isEmpty ? widget.local : board.settings.local;
  @override
  void initState() {
    super.initState();
    if (widget.layoutFile case final file?) {
      autoBackup = AutoBackup(
        widget.store,
        Directory('${file.parent.path}/auto-backups'),
        widget.clock,
      );
      unawaited(autoBackup!.start());
    }
    if (widget.store case LocalInbox local) {
      lan = LanSync(local, host: !mobile);
      if (!localTest) unawaited(lan!.load());
    }
    restorePanels();
    unawaited(syncAppearance(ref.read(_appearance)));
    loadPhotoAccent();
    if (usePackIcon) unawaited(syncIcon());
    WidgetsBinding.instance.addObserver(this);
    desktop.setMethodCallHandler((call) async {
      if (!mounted) return;
      if (call.method == 'shown') {
        lastShown = widget.clock();
        repaint();
      }
      if (call.method == 'capture') await capture();
      if (call.method == 'alerts') await showAlerts();
    });
    configureDesktop();
    pending = DayView(board, widget.clock()).alerts;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = widget.clock();
      if (!delivering &&
          pending.isNotEmpty &&
          !pending.first.time.isAfter(now)) {
        deliverAlerts();
      }
      if (checked == null || now.difference(checked!).inMinutes >= 30) {
        checked = now;
        for (final s in board.series.where((s) => s.subscription)) {
          if (s.success == null ||
              now.difference(DateTime.parse(s.success!)).inMinutes >= 30) {
            refreshSubscription(s, automatic: true);
          }
        }
      }
      if (calendarDay(local(now.toUtc())) != day.today) {
        pending = DayView(board, now).alerts;
        extendRange(local(now.toUtc()));
      }
      if (now.millisecondsSinceEpoch ~/ 60000 !=
              day.now.millisecondsSinceEpoch ~/ 60000 ||
          day.now.microsecondsSinceEpoch % 60000000 == 0 && now != day.now ||
          calendarDay(local(now.toUtc())) != day.today) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    unawaited(autoBackup?.check());
    final now = widget.clock();
    if (calendarDay(local(now.toUtc())) != day.today) {
      extendRange(local(now.toUtc()));
    }
    pending = DayView(board, now).alerts;
    if (mobile) syncAndroid();
    setState(() {});
  }

  void shift(int delta) {
    setState(() {
      offset = delta == 0 ? 0 : offset + delta;
    });
    extendRange(DateTime.utc(day.date.year, day.date.month + offset + 1));
    top();
  }

  Board get board => widget.board;
  TaskStore get store => widget.store;
  final scaffold = GlobalKey<ScaffoldState>();
  Section section = Section.home;
  String? listId;
  Filter? filter;
  String? savedId;
  String? selection;
  final collapsed = <String>{};
  final search = TextEditingController();
  final scroll = ScrollController();
  bool searching = false;
  bool showPlanner = true;
  int childRequest = 0;
  (String, Stage)? docked;
  bool get canDock =>
      !mobile &&
      MediaQuery.sizeOf(context).width >= 1100 &&
      (section == Section.tasks || section == Section.smart);
  void findAll() {
    navigate(Section.tasks, null);
    setState(() => searching = true);
  }

  void closeDock() => setState(() => docked = null);

  TaskOrder order = TaskOrder.manual;

  @override
  void dispose() {
    lan?.dispose();
    autoBackup?.dispose();
    timer.cancel();
    desktop.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void top() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void navigate(Section page, String? id, {String? select}) {
    if (scaffold.currentState?.isDrawerOpen ?? false) {
      scaffold.currentState!.closeDrawer();
    }
    if (!mounted) return;
    notices.currentState?.clearSnackBars();
    setState(() {
      docked = null;
      section = page;
      savedId = null;
      filter = page == Section.smart ? Filter.values.byName(id!) : null;
      offset = 0;
      listId = filter == null ? id : null;
      selection = select;
      searching = false;
      search.clear();
      collapsed.clear();
      order = TaskOrder.manual;
    });
    loadPhotoAccent();
    top();
  }

  void reveal(String id, String list) {
    final target = list == board.inbox.id ? null : list;
    navigate(Section.tasks, target, select: id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final index = board
          .rows(listId: target)
          .indexWhere((r) => r.node.id == id);
      if (index > 0) {
        scroll.jumpTo((index * 54.0).clamp(0, scroll.position.maxScrollExtent));
      }
    });
  }

  Widget pageHeader(
    String title, {
    Widget? beside,
    List<Widget> actions = const [],
  }) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final label = Text(
      title,
      key: const ValueKey('page-title'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 25,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: hasBackground ? Colors.white : pageAccent,
      ),
    );
    final header = SizedBox(
      height: math.max(40, MediaQuery.textScalerOf(context).scale(32)),
      child: Row(
        children: [
          if (narrow && !mobile)
            SizedBox(
              width: 40,
              child: DrawerButton(
                onPressed: () => scaffold.currentState?.openDrawer(),
              ),
            ),
          if (beside == null)
            Expanded(child: label)
          else ...[
            label,
            const SizedBox(width: 18),
            Expanded(child: beside),
          ],
          ...actions,
          IconButton(
            tooltip: '更换背景',
            onPressed: chooseBackground,
            icon: const Icon(Icons.more_horiz),
          ),

          if (board.routine.enabled)
            IconButton(
              tooltip: '提醒中心',
              onPressed: showAlerts,
              icon: Icon(
                delivered.isEmpty
                    ? Icons.notifications_none
                    : Icons.notifications_active,
                color: hasBackground ? Colors.white : pageAccent,
                size: 20,
              ),
            ),
        ],
      ),
    );
    if (!hasBackground) return header;
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
          hoverColor: Colors.white24,
        ),
      ),
      child: header,
    );
  }

  @override
  Widget build(BuildContext context) {
    day = DayView(
      board,
      widget.clock(),
      offset: offset,
      deviceTime: widget.local,
    );
    final special = [
      Section.home,
      Section.events,
      Section.settings,
      Section.calendar,
      Section.review,
    ].contains(section);
    final width = MediaQuery.sizeOf(context).width;
    final narrow = mobile || width < 760;
    final archive = section == Section.projects;
    final saved = board.filters.where((f) => f.id == savedId).firstOrNull;
    final tasks = section == Section.tasks && saved == null;
    final stage = switch (section) {
      Section.done => Stage.done,
      Section.archived => Stage.archived,
      Section.trash => Stage.trash,
      _ => Stage.active,
    };
    final query = search.text.trim();
    final rows = special
        ? <TreeRow>[]
        : board.rows(
            matching:
                saved?.matches(day) ??
                (filter == null ? null : day.ids(filter!)),
            listId: listId,
            stage: saved?.finished == true ? Stage.done : stage,
            historical: archive,
            query: query,
            collapsed: collapsed,
            order: order,
          );
    final completed = tasks
        ? board
              .rows(listId: listId, stage: Stage.done, query: query)
              .where((r) => !board.lists[r.node.listId]!.archived)
              .toList()
        : <TreeRow>[];
    final expanded = expandedDone.contains(listId);
    final visible = [...rows, if (expanded) ...completed];
    final draggable = tasks && query.isEmpty && order == TaskOrder.manual;
    final projects = board.lists.values
        .where(
          (l) =>
              l.archived &&
              (l.name.toLowerCase().contains(query.toLowerCase()) ||
                  rows.any((r) => r.node.listId == l.id)),
        )
        .toList();
    final overview = archive && listId == null;
    final name = saved != null
        ? saved.name
        : filter != null
        ? filterNames[filter!.index]
        : board.lists[listId]?.name ??
              (tasks ? '总任务' : sectionNames[section.index]);
    final current = canDock && docked != null ? board.nodes[docked!.$1] : null;
    final nav = SideNavigation(
      logo: usePackIcon && !iconError && pack?.icon != null
          ? Image.memory(
              pack!.icon!,
              width: 33,
              height: 33,
              key: const ValueKey('pack-logo'),
              errorBuilder: (_, _, _) =>
                  Icon(Icons.done_rounded, color: pageAccent, size: 33),
            )
          : null,
      search: findAll,
      compact: navCompact && !narrow,
      collapse: narrow ? null : toggleNavigation,
      board: board,
      section: section,
      listId: filter?.name ?? listId,
      open: navigate,
      manage: manage,
    );
    final base = Theme.of(context);
    final workspace = Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(primary: pageAccent),
      ),
      child: Scaffold(
        key: scaffold,
        bottomNavigationBar: mobile ? mobileBar() : null,
        drawer: narrow
            ? Drawer(
                width: mobile ? 300 : 246,
                child: mobile ? SafeArea(child: nav) : nav,
              )
            : null,
        body: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyN, control: true):
                capture,
            const SingleActivator(LogicalKeyboardKey.keyF, control: true):
                findAll,
            if (current != null || searching)
              const SingleActivator(LogicalKeyboardKey.escape): () {
                if (current != null) {
                  closeDock();
                } else {
                  setState(() {
                    searching = false;
                    search.clear();
                  });
                }
              },
          },
          child: Focus(
            autofocus: true,
            child: Row(
              children: [
                if (!narrow) nav,
                Expanded(
                  child: _CenterPane(
                    messenger: notices,
                    child: Ink(
                      decoration: workspaceDecoration(),
                      child: workspaceSurface(
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            narrow ? 16 : 24,
                            14,
                            narrow ? 16 : 24,
                            0,
                          ),
                          child: Column(
                            children: [
                              if (section != Section.calendar) ...[
                                pageHeader(
                                  name,
                                  actions: [
                                    if (archive && !overview)
                                      IconButton(
                                        tooltip: '返回历史项目',
                                        icon: const Icon(Icons.arrow_back),
                                        onPressed: () =>
                                            navigate(Section.projects, null),
                                      ),
                                    if (section == Section.home && !mobile)
                                      IconButton(
                                        tooltip: showPlanner
                                            ? '隐藏今日日程'
                                            : '显示今日日程',
                                        icon: Icon(
                                          showPlanner
                                              ? Icons.view_sidebar
                                              : Icons.view_sidebar_outlined,
                                          color: hasBackground
                                              ? Colors.white
                                              : pageAccent,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(
                                          () => showPlanner = !showPlanner,
                                        ),
                                      ),
                                    if (section == Section.home && mobile)
                                      Text(
                                        '${day.date.month}月${day.date.day}日',
                                        style: backgroundLabel,
                                      ),
                                    if (section == Section.home && !mobile)
                                      Text(
                                        '${day.date.month}月${day.date.day}日  星期${"一二三四五六日"[day.date.weekday - 1]}',
                                        style: backgroundLabel,
                                      ),
                                    if (section == Section.tasks &&
                                        store is LocalInbox)
                                      IconButton(
                                        tooltip: '组合筛选',
                                        icon: Icon(
                                          saved == null
                                              ? Icons.filter_alt_outlined
                                              : Icons.filter_alt,
                                        ),
                                        onPressed: chooseFilter,
                                      ),
                                    if (!special)
                                      IconButton(
                                        tooltip: searching ? '关闭搜索' : '搜索',
                                        icon: Icon(
                                          searching
                                              ? Icons.close
                                              : Icons.search,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            searching = !searching;
                                            search.clear();
                                          });
                                          top();
                                        },
                                      ),
                                    if (!special && !overview)
                                      PopupMenuButton<TaskOrder>(
                                        tooltip: '排序',
                                        color: context.panel,
                                        iconColor: hasBackground
                                            ? Colors.white
                                            : pageAccent,
                                        initialValue: order,
                                        icon: const Icon(Icons.sort_rounded),
                                        itemBuilder: (_) => [
                                          for (final o in TaskOrder.values)
                                            CheckedPopupMenuItem(
                                              value: o,
                                              checked: order == o,
                                              child: Text(_orders[o.index]),
                                            ),
                                        ],
                                        onSelected: (v) {
                                          setState(() => order = v);
                                          top();
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                              if (special)
                                Expanded(child: dashboardSurface())
                              else ...[
                                if (filter == Filter.week ||
                                    filter == Filter.month)
                                  Material(
                                    color: context.panel,
                                    child: periodBar(),
                                  ),
                                if (searching)
                                  TextField(
                                    autofocus: true,
                                    controller: search,
                                    onChanged: (_) {
                                      setState(() {});
                                      top();
                                    },
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: context.panel,
                                      prefixIcon: const Icon(Icons.search),
                                      hintText: overview
                                          ? '搜索列表、标题、备注或标签'
                                          : '搜索标题、备注或标签',
                                    ),
                                  ),
                                if (archive && !overview)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '项目已归档',
                                          style: backgroundLabel,
                                        ),
                                      ),
                                      TextButton.icon(
                                        style: hasBackground
                                            ? TextButton.styleFrom(
                                                foregroundColor: Colors.white,
                                              )
                                            : null,
                                        onPressed: () => manage(listId, '恢复列表'),
                                        icon: const Icon(Icons.restore),
                                        label: const Text('恢复列表'),
                                      ),
                                    ],
                                  ),
                                if (searching) const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        overview
                                            ? '${projects.length} 个项目'
                                            : tasks && query.isEmpty
                                            ? '${board.nodes.values.where((n) => board.isActive(n) && (listId == null || n.listId == listId)).length} 个任务'
                                            : '${rows.length + completed.length} 个结果',
                                        style: backgroundLabel,
                                      ),
                                    ),
                                    Text(
                                      overview ? '本机存储' : _orders[order.index],
                                      style: backgroundLabel,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: overview
                                      ? _projects(projects)
                                      : rows.isEmpty && completed.isEmpty
                                      ? _Empty(
                                          onPhoto: hasBackground,
                                          text: query.isNotEmpty
                                              ? '没有匹配的任务'
                                              : tasks
                                              ? '还没有任务'
                                              : '暂无记录',
                                        )
                                      : ReorderableListView.builder(
                                          scrollController: scroll,
                                          buildDefaultDragHandles: false,
                                          proxyDecorator: _dragPreview,
                                          onReorderItem: (from, to) {
                                            if (draggable) {
                                              reorderRows(rows, from, to);
                                            }
                                          },
                                          itemCount:
                                              visible.length +
                                              (completed.isEmpty ? 0 : 1),
                                          itemBuilder: (_, index) {
                                            if (index == rows.length) {
                                              return _CompletedHeader(
                                                key: ValueKey(('done', listId)),
                                                count: completed.length,
                                                expanded: expanded,
                                                onTap: () => setState(() {
                                                  if (!expandedDone.add(
                                                    listId,
                                                  )) {
                                                    expandedDone.remove(listId);
                                                  }
                                                }),
                                              );
                                            }
                                            final row =
                                                    visible[index > rows.length
                                                        ? index - 1
                                                        : index],
                                                n = row.node;
                                            final tile = TaskRow(
                                              row: row,
                                              board: board,
                                              selected:
                                                  (current?.id ?? selection) ==
                                                  n.id,
                                              showList: listId == null,
                                              collapsed: collapsed.contains(
                                                n.id,
                                              ),
                                              activate: () =>
                                                  perform(n, Command.expand),
                                              perform: perform,
                                              toggle: () => setState(() {
                                                if (!collapsed.add(n.id)) {
                                                  collapsed.remove(n.id);
                                                }
                                              }),
                                            );
                                            return Column(
                                              key: ValueKey(n.id),
                                              children: [
                                                draggable && index < rows.length
                                                    ? _TaskDragStart(
                                                        index: index,
                                                        child: tile,
                                                      )
                                                    : tile,
                                              ],
                                            );
                                          },
                                        ),
                                ),
                              ],
                              if (section == Section.home ||
                                  (tasks &&
                                      !searching &&
                                      (!mobile || listId != null)))
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 12,
                                    bottom: 20,
                                  ),
                                  child: Composer(
                                    key: ValueKey((section, listId, filter)),
                                    autoFocus: !mobile,
                                    hint: mobile && section == Section.home
                                        ? '添加到今天'
                                        : '添加任务',
                                    today: day.date,
                                    add: (title, due) async {
                                      if (section == Section.home) {
                                        await store.createTask(
                                          TaskFields(
                                            title.value,
                                            due: due,
                                            planned: calendarDay(
                                              local(widget.clock().toUtc()),
                                            ),
                                          ),
                                        );
                                      } else if (listId == null &&
                                          due == null) {
                                        await store.add(title);
                                      } else {
                                        await store.createTask(
                                          TaskFields(title.value, due: due),
                                          listId: listId,
                                        );
                                      }
                                    },
                                    onSaved: () {
                                      if (tasks) {
                                        setState(() {
                                          selection = null;
                                          order = TaskOrder.manual;
                                        });
                                        top();
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (current != null)
                  SizedBox(
                    key: const ValueKey('task-panel'),
                    width: 360,
                    child: Material(
                      color: context.canvas,
                      child: TaskDetail(
                        key: ValueKey(current.id),
                        node: current,
                        board: board,
                        local: local,
                        addChild: addChild,
                        childRequest: childRequest,
                        saveInline: saveInline,
                        today: day.date,
                        perform: perform,
                        close: closeDock,
                        openBlock: (e) => editBlock(existing: e),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return mobile
        ? ColoredBox(
            color: context.canvas,
            child: SafeArea(bottom: false, child: workspace),
          )
        : workspace;
  }

  Widget _projects(List<Project> projects) {
    if (projects.isEmpty) return _Empty(text: '暂无历史项目', onPhoto: hasBackground);
    return ListView.builder(
      controller: scroll,
      itemCount: projects.length,
      itemBuilder: (_, i) {
        final list = projects[i];
        return ListTile(
          tileColor: context.panel,
          leading: const Icon(Icons.folder_outlined),
          title: Text(list.name),
          subtitle: Text(
            '${board.nodes.values.where((n) => n.listId == list.id && n.stage != Stage.trash).length} 个任务',
          ),
          trailing: TextButton(
            onPressed: () => manage(list.id, '恢复列表'),
            child: const Text('恢复列表'),
          ),
          onTap: () => navigate(Section.projects, list.id),
        );
      },
    );
  }
}

const _orders = ['手动排序', '按计划日期', '按截止日期', '按优先级'];

class _CompletedHeader extends StatelessWidget {
  const _CompletedHeader({
    required super.key,
    required this.count,
    required this.expanded,
    required this.onTap,
  });
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        expanded: expanded,
        child: Material(
          color: context.dark
              ? const Color(0xeb313c48)
              : const Color(0xbfffffff),
          borderRadius: BorderRadius.circular(5),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_down
                          : Icons.chevron_right,
                      size: 16,
                      color: context.ink,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '已完成  $count',
                      style: TextStyle(fontSize: 14, color: context.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, this.onPhoto = false});
  final bool onPhoto;
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withValues(alpha: .12),
              context.panel,
            ),
            child: Icon(
              Icons.move_to_inbox_outlined,
              size: 35,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(
              color: onPhoto ? Colors.white : context.ink,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _dragPreview(Widget child, int index, Animation<double> animation) {
  const radius = BorderRadius.all(Radius.circular(14));
  return AnimatedBuilder(
    animation: animation,
    child: ClipRRect(
      borderRadius: radius,
      child: Builder(
        builder: (context) => Theme(
          data: Theme.of(context).copyWith(
            dividerTheme: const DividerThemeData(color: Colors.transparent),
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashFactory: NoSplash.splashFactory,
          ),
          child: child,
        ),
      ),
    ),
    builder: (context, content) {
      final lift = Curves.easeOutCubic.transform(animation.value);
      return Transform.scale(
        scale: 1 + 0.008 * lift,
        child: DecoratedBox(
          key: const ValueKey('task-drag-preview'),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: context.dark ? context.panel : const Color(0xfff4fcf9),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: .14 * lift),
                blurRadius: 20 * lift,
                offset: Offset(0, 6 * lift),
              ),
              BoxShadow(
                color: context.ink.withValues(alpha: .06 * lift),
                blurRadius: 5 * lift,
                offset: Offset(0, 2 * lift),
              ),
            ],
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: .22 * lift),
              ),
            ),
            child: content,
          ),
        ),
      );
    },
  );
}

class _TaskDragStart extends ReorderableDragStartListener {
  const _TaskDragStart({required super.index, required super.child});

  @override
  DelayedMultiDragGestureRecognizer createRecognizer() =>
      DelayedMultiDragGestureRecognizer(
        delay: const Duration(milliseconds: 200),
        debugOwner: this,
      );
}

// Keep transient messages inside the work area even when panes change size.
class _CenterPane extends StatelessWidget {
  const _CenterPane({required this.messenger, required this.child});
  final GlobalKey<ScaffoldMessengerState> messenger;
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final inset = math.max(12.0, (size.maxWidth - 400) / 2);
      return SnackBarTheme(
        data: Theme.of(context).snackBarTheme
            .copyWith(insetPadding: EdgeInsets.fromLTRB(inset, 0, inset, 88)),
        child: ScaffoldMessenger(
          key: messenger,
          child: Scaffold(body: child),
        ),
      );
    },
  );
}
