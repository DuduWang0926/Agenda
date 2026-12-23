import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException;

import 'package:file_selector/file_selector.dart';

import '../domain/ics.dart';
import '../platform/feeds.dart';

import 'dart:math' as math;

import '../platform/backup_files.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/inbox.dart';
import '../domain/tasks.dart';
import 'composer.dart';
import 'dialogs.dart';
import 'editor.dart';
import 'navigation.dart';
import 'task_views.dart';

part 'actions.dart';
part 'dashboard.dart';
part 'day_forms.dart';
part 'calendar_view.dart';
part 'schedule_forms.dart';
part 'backup.dart';
part 'repeat_panel.dart';
part 'execution.dart';
part 'review.dart';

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

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Agenda',
    debugShowCheckedModeBanner: false,
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        primary: accent,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Segoe UI',
      fontFamilyFallback: const ['Microsoft YaHei UI', 'Microsoft YaHei'],
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
      ),
    ),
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
                SelectableText(e.toString(), style: small),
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

class _Workspace extends StatefulWidget {
  const _Workspace({
    required this.board,
    required this.store,
    required this.local,
    required this.clock,
    required this.files,
  });
  final Board board;
  final TaskStore store;
  final LocalTime local;
  final Clock clock;
  final BackupFiles files;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> with WidgetsBindingObserver {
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
      pending = DayView(board, widget.clock()).alerts;
      final r = board.routine, before = old.board.routine;
      if (r.key != before.key || r.enabled != before.enabled) {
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
    if (state == AppLifecycleState.resumed) setState(() {});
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
  String? selection;
  final collapsed = <String>{};
  final search = TextEditingController();
  final scroll = ScrollController();
  bool searching = false;
  TaskOrder order = TaskOrder.manual;

  @override
  void dispose() {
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
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      section = page;
      filter = page == Section.smart ? Filter.values.byName(id!) : null;
      offset = 0;
      listId = filter == null ? id : null;
      selection = select;
      searching = false;
      search.clear();
      collapsed.clear();
      order = TaskOrder.manual;
    });
    top();
  }

  void reveal(String id, String list) {
    navigate(Section.tasks, list, select: id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final index = board.rows(listId: list).indexWhere((r) => r.node.id == id);
      if (index > 0) {
        scroll.jumpTo((index * 64.0).clamp(0, scroll.position.maxScrollExtent));
      }
    });
  }

  void select(TaskNode node, bool wide) {
    setState(() => selection = node.id);
    if (!wide) perform(node, Command.expand);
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
    final narrow = width < 760;
    final archive = section == Section.projects;
    final tasks = section == Section.tasks;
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
            matching: filter == null ? null : day.ids(filter!),
            listId: listId,
            stage: stage,
            historical: archive,
            query: query,
            collapsed: collapsed,
            order: order,
          );
    final projects = board.lists.values
        .where(
          (l) =>
              l.archived &&
              (l.name.toLowerCase().contains(query.toLowerCase()) ||
                  rows.any((r) => r.node.listId == l.id)),
        )
        .toList();
    final overview = archive && listId == null;
    final wide = width >= 1030 && !overview && rows.isNotEmpty;
    final current =
        rows.where((r) => r.node.id == selection).firstOrNull?.node ??
        rows.firstOrNull?.node;
    final name = filter != null
        ? filterNames[filter!.index]
        : board.lists[listId]?.name ??
              (tasks ? '总任务' : sectionNames[section.index]);
    final nav = SideNavigation(
      board: board,
      section: section,
      listId: filter?.name ?? listId,
      open: navigate,
      manage: manage,
    );
    return Scaffold(
      key: scaffold,
      drawer: narrow ? Drawer(width: 218, child: nav) : null,
      body: Row(
        children: [
          if (!narrow) nav,
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: section == Section.calendar ? 1600 : 1000,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: narrow
                        ? 16
                        : wide
                        ? 24
                        : 44,
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: narrow ? 20 : 36),
                      Row(
                        children: [
                          if (narrow) const DrawerButton(),
                          if (archive && !overview)
                            BackButton(
                              onPressed: () => navigate(Section.projects, null),
                            ),
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                          ),
                          if (board.routine.enabled)
                            IconButton(
                              tooltip: '提醒中心',
                              onPressed: showAlerts,
                              icon: Icon(
                                delivered.isEmpty
                                    ? Icons.notifications_none
                                    : Icons.notifications_active,
                                color: accent,
                              ),
                            ),
                          if (section == Section.home)
                            Text(day.today, style: small),
                          if (!special)
                            IconButton(
                              tooltip: searching ? '关闭搜索' : '搜索',
                              icon: Icon(
                                searching ? Icons.close : Icons.search,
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
                      const SizedBox(height: 20),
                      if (special)
                        Expanded(child: dashboard())
                      else ...[
                        if (filter == Filter.week || filter == Filter.month)
                          periodBar(),
                        if (searching)
                          TextField(
                            autofocus: true,
                            controller: search,
                            onChanged: (_) {
                              setState(() {});
                              top();
                            },
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: overview
                                  ? '搜索列表、标题、备注或标签'
                                  : '搜索标题、备注或标签',
                            ),
                          )
                        else if (tasks)
                          Composer(
                            key: ValueKey(listId),
                            add: (title) async {
                              if (listId == null || listId == board.inbox.id) {
                                await store.add(title);
                              } else {
                                await store.createTask(
                                  TaskFields(title.value),
                                  listId: listId,
                                );
                              }
                            },
                            onSaved: () {
                              setState(() {
                                selection = null;
                                order = TaskOrder.manual;
                              });
                              top();
                            },
                          ),
                        if (archive && !overview)
                          Row(
                            children: [
                              const Expanded(
                                child: Text('项目已归档', style: small),
                              ),
                              TextButton.icon(
                                onPressed: () => manage(listId, '恢复列表'),
                                icon: const Icon(Icons.restore),
                                label: const Text('恢复列表'),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                overview
                                    ? '${projects.length} 个项目'
                                    : tasks && query.isEmpty
                                    ? '${board.nodes.values.where((n) => board.isActive(n) && (listId == null || n.listId == listId)).length} 个任务'
                                    : '${rows.length} 个结果',
                                style: small,
                              ),
                            ),
                            if (tasks && listId == null && !searching)
                              const Text('新增至收件箱  ·  ', style: small),
                            Text(
                              overview ? '本机存储' : _orders[order.index],
                              style: small,
                            ),
                          ],
                        ),
                        const Divider(height: 20, color: line),
                        Expanded(
                          child: overview
                              ? _projects(projects)
                              : rows.isEmpty
                              ? _Empty(
                                  text: query.isNotEmpty
                                      ? '没有匹配的任务'
                                      : listId == board.inbox.id
                                      ? '收件箱还是空的'
                                      : tasks
                                      ? '还没有任务'
                                      : '暂无记录',
                                )
                              : ListView.separated(
                                  controller: scroll,
                                  itemCount: rows.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    color: line,
                                    height: 5,
                                    indent: 8,
                                    endIndent: 8,
                                  ),
                                  itemBuilder: (_, index) {
                                    final row = rows[index], n = row.node;
                                    return TaskRow(
                                      key: ValueKey(n.id),
                                      row: row,
                                      board: board,
                                      selected: wide && current?.id == n.id,
                                      showList: listId == null,
                                      collapsed: collapsed.contains(n.id),
                                      activate: () => select(n, wide),
                                      perform: perform,
                                      toggle: () => setState(() {
                                        if (!collapsed.add(n.id)) {
                                          collapsed.remove(n.id);
                                        }
                                      }),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (wide && current != null)
            Container(
              width: (width * .29).clamp(330, 430),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: line)),
                color: Color(0xfffafcfb),
              ),
              child: TaskDetail(
                key: ValueKey(current.id),
                openBlock: (e) => editBlock(existing: e),
                node: current,
                board: board,
                perform: perform,
                local: local,
              ),
            ),
        ],
      ),
    );
  }

  Widget _projects(List<Project> projects) {
    if (projects.isEmpty) return const _Empty(text: '暂无历史项目');
    return ListView.builder(
      controller: scroll,
      itemCount: projects.length,
      itemBuilder: (_, i) {
        final list = projects[i];
        return ListTile(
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

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 34,
            backgroundColor: mint,
            child: Icon(Icons.move_to_inbox_outlined, size: 35, color: accent),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
