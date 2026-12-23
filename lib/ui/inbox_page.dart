import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/inbox.dart';
import 'composer.dart';
import 'navigation.dart';

final inboxProvider = FutureProvider<Inbox>(
  (ref) => throw UnimplementedError(),
  retry: (_, _) => null,
);
final localTimeProvider = Provider<LocalTime>(
  (ref) =>
      (utc) => utc.toLocal(),
);

final _tasksProvider = StreamProvider<List<InboxTask>>((ref) async* {
  final inbox = await ref.watch(inboxProvider.future);
  yield* inbox.watchTasks();
}, retry: (_, _) => null);

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Agenda',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: accent),
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Segoe UI',
      fontFamilyFallback: const ['Microsoft YaHei UI', 'Microsoft YaHei'],
    ),
    home: const _InboxPage(),
  );
}

class _InboxPage extends ConsumerStatefulWidget {
  const _InboxPage();

  @override
  ConsumerState<_InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<_InboxPage> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(_tasksProvider);
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final navigation = SideNavigation(count: data.value?.length);
    return Scaffold(
      drawer: narrow ? Drawer(width: 218, child: navigation) : null,
      body: Row(
        children: [
          if (!narrow) navigation,
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: narrow ? 16 : 44),
                  child: data.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('无法读取收件箱，请检查本地数据目录和访问权限。'),
                            const SizedBox(height: 12),
                            SelectableText(
                              error.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () => ref.invalidate(inboxProvider),
                              child: const Text('重新加载'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (tasks) => CustomScrollView(
                      controller: scroll,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              SizedBox(height: narrow ? 20 : 38),
                              Row(
                                children: [
                                  if (narrow) const DrawerButton(),
                                  const Expanded(
                                    child: Text(
                                      '收件箱',
                                      style: TextStyle(
                                        color: ink,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 28,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.storage_rounded,
                                    color: muted,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    '本机存储',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Composer(
                                inbox: ref.read(inboxProvider).requireValue,
                                onSaved: () {
                                  if (scroll.hasClients) scroll.jumpTo(0);
                                },
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                        if (tasks.isEmpty)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyInbox(),
                          )
                        else ...[
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '全部任务 · ${tasks.length}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: ink,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      '最近添加优先',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24, color: line),
                              ],
                            ),
                          ),
                          SliverList.builder(
                            itemCount: tasks.length,
                            itemBuilder: (_, index) {
                              final task = tasks[index];
                              return _TaskRow(
                                key: ValueKey(task.id),
                                task: task,
                                time: ref.read(localTimeProvider)(
                                  task.createdAt,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({super.key, required this.task, required this.time});
  final InboxTask task;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${time.year}-${two(time.month)}-${two(time.day)}  ${two(time.hour)}:${two(time.minute)}';
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 4),
        child: Row(
          children: [
            const Icon(Icons.notes_rounded, color: accent, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: SelectableText(
                task.title,
                style: const TextStyle(color: ink, fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Text(stamp, style: const TextStyle(fontSize: 12, color: muted)),
          ],
        ),
      ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.only(bottom: 64),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: Color(0xffe6f5ef),
            child: Icon(Icons.move_to_inbox_outlined, size: 40, color: accent),
          ),
          SizedBox(height: 18),
          Text(
            '收件箱还是空的',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text('只需一个标题，就能记下第一件事。', style: TextStyle(color: muted)),
        ],
      ),
    ),
  );
}
