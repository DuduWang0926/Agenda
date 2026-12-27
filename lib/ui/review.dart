part of 'inbox_page.dart';

class _ReviewPanel extends StatefulWidget {
  const _ReviewPanel({
    required this.workspace,
    required this.source,
    required this.today,
  });
  final _WorkspaceState workspace;
  final Board source;
  final String today;
  @override
  State<_ReviewPanel> createState() => _ReviewState();
}

class _ReviewState extends State<_ReviewPanel> {
  bool weekly = true;
  int offset = 0;
  late Future<Review> result;
  _WorkspaceState get w => widget.workspace;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(_ReviewPanel old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source || old.today != widget.today) load();
  }

  void load() {
    final first = weekly ? calendarDay(w.day.week) : widget.today;
    result = w.store.review(
      shiftDate(first, offset * (weekly ? 7 : 1)),
      weekly ? 7 : 1,
    );
  }

  void change(bool week, int value) => setState(() {
    weekly = week;
    offset = value;
    load();
  });
  Widget heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: context.ink,
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<Review>(
    future: result,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(messageFor(snapshot.error!)));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final r = snapshot.data!, board = widget.source;
      final next = shiftDate(r.start, 7), after = shiftDate(next, 7);
      final coming =
          board.nodes.values.where((n) {
            final d = w.day.dueDay(n.fields);
            return board.isActive(n) &&
                d != null &&
                d.compareTo(next) >= 0 &&
                d.compareTo(after) < 0;
          }).toList()..sort(
            (a, b) =>
                w.day.dueDay(a.fields)!.compareTo(w.day.dueDay(b.fields)!),
          );
      final stale = board.stalled(w.day.now);
      Widget candidate(TaskNode n) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(n.fields.title),
        subtitle: Text(
          '${board.path(n.id)} · 截止 ${w.day.dueDay(n.fields) ?? "未设置"}',
        ),
        onTap: () => w.perform(n, Command.expand),
        trailing: TextButton.icon(
          onPressed: () => w.editBlock(
            task: n,
            start: civilDate(next).add(const Duration(hours: 9)),
          ),
          icon: const Icon(Icons.more_time),
          label: const Text('排到下周'),
        ),
      );
      final accent = Theme.of(context).colorScheme.primary;
      final mint = Color.alphaBlend(
        accent.withValues(alpha: .12),
        context.panel,
      );
      final metrics = {
        '已完成': '${r.completed.length} 项',
        '未完成': '${r.open.length} 项',
        '其中结转': '${r.carried.length} 项',
        '未完成存档': '${r.archived.length} 项',
        '计划 ${r.planned.length} 项': durationText(r.estimated),
        '已排': durationText(r.scheduled),
        '实际投入': durationText(r.actual),
        '完工偏差': '${r.deviation > 0 ? "+" : ""}${durationText(r.deviation)}',
      };
      return ListView(
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              for (final week in [false, true])
                ChoiceChip(
                  label: Text(week ? '周回顾' : '日回顾'),
                  selected: week == weekly,
                  selectedColor: mint,
                  checkmarkColor: accent,
                  labelStyle: TextStyle(
                    color: week == weekly ? accent : context.ink,
                  ),
                  onSelected: (_) => change(week, 0),
                ),
              IconButton(
                tooltip: '上一期',
                onPressed: () => change(weekly, offset - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${r.start}${weekly ? " — ${shiftDate(r.start, 6)}" : ""}'),
              IconButton(
                tooltip: '下一期',
                onPressed: offset < 0 ? () => change(weekly, offset + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
              TextButton(
                onPressed: () => change(weekly, 0),
                child: const Text('回到本期'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final m in metrics.entries)
                Container(
                  width: 180,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.key, style: context.small),
                      Text(
                        m.value,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '未完成包含期前结转及本期计划。完工偏差为本期完成任务的累计投入减估时，缺估时的任务不参与。',
            style: context.small,
          ),
          heading('项目时间分布'),
          if (r.projects.isEmpty)
            Text('本期还没有记录投入，可从任务详情添加。', style: context.small),
          for (final p in r.projects.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${board.lists[p.key]?.name ?? "已移除项目"} · ${durationText(p.value)} · ${(p.value * 100 / r.actual).round()}%',
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: p.value / r.actual,
                    color: accent,
                    backgroundColor: context.line,
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          if (weekly && offset == 0) ...[
            heading('下周截止 · $next 起'),
            if (coming.isEmpty) Text('下周没有待截止任务', style: context.small),
            for (final n in coming) candidate(n),
            heading('连续 14 天没有新增、完工或投入的项目'),
            if (stale.isEmpty) Text('暂无停滞项目', style: context.small),
            for (final p in stale)
              ExpansionTile(
                title: Text(board.lists[p]!.name),
                children: [
                  for (final n in board.nodes.values.where(
                    (n) => n.listId == p && board.isActive(n),
                  ))
                    candidate(n),
                ],
              ),
            heading('安排下周任务'),
            for (final id in r.open.where(
              (id) =>
                  board.nodes.containsKey(id) && !coming.any((n) => n.id == id),
            ))
              candidate(board.nodes[id]!),
          ],
          const SizedBox(height: 40),
        ],
      );
    },
  );
}
