import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/tasks.dart';
import 'navigation.dart';

enum Command {
  depends('前置任务', Icons.account_tree_outlined),
  work('记录投入', Icons.timer_outlined),
  alerts('提醒', Icons.notifications_none),
  repeat('重复设置', Icons.repeat),
  schedule('添加排期', Icons.more_time),
  today('加入今天', Icons.today),
  plan('重新安排', Icons.date_range),
  clear('移回总任务', Icons.remove_circle_outline),
  edit('编辑', Icons.edit_outlined),
  child('添加子任务', Icons.add),
  move('移动任务', Icons.drive_file_move_outline),
  up('上移', Icons.arrow_upward),
  down('下移', Icons.arrow_downward),
  complete('标记完成', Icons.task_alt),
  undo('撤销完成', Icons.undo),
  archive('未完成存档', Icons.inventory_2_outlined),
  restore('恢复', Icons.restore),
  delete('移入回收站', Icons.delete_outline),
  history('变更历史', Icons.history),
  expand('独立详情', Icons.open_in_full);

  const Command(this.label, this.icon);
  final String label;
  final IconData icon;
}

typedef TaskCallback = void Function(TaskNode node, Command action);

List<Command> commands(Board board, TaskNode node) => [
  if (board.isActive(node)) ...[
    Command.edit,
    Command.schedule,
    Command.repeat,
    Command.depends,
    Command.alerts,
    Command.today,
    Command.plan,
    if (node.fields.planned != null) Command.clear,
    Command.child,
    Command.move,
    Command.up,
    Command.down,
    Command.complete,
    Command.archive,
  ],
  if (node.stage == Stage.done) Command.undo,
  if (node.stage == Stage.trash || node.stage == Stage.archived)
    Command.restore,
  if (node.stage != Stage.trash) Command.work,
  Command.history,
  Command.expand,
  if (node.stage != Stage.trash && !board.lists[node.listId]!.archived)
    Command.delete,
];

String stamp(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${calendarDay(time)}  ${two(time.hour)}:${two(time.minute)}';
}

String dueLabel(TaskFields f) =>
    [f.due, f.dueTime, f.zone].whereType<String>().join(' ');
String progressLabel((int, int) p) => '${p.$1}/${p.$2}';

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.row,
    required this.board,
    required this.selected,
    required this.collapsed,
    required this.activate,
    required this.toggle,
    required this.perform,
    required this.showList,
    this.hint,
  });
  final Board board;
  final TreeRow row;
  final String? hint;
  final bool selected, collapsed, showList;
  final VoidCallback activate, toggle;
  final TaskCallback perform;

  @override
  Widget build(BuildContext context) {
    final n = row.node, f = n.fields, p = board.progress(n.id);
    final warnings = f.conflicts(board.nodes[n.parentId]?.fields);
    final subtitle = [
      if (board.waiting(n.id).isNotEmpty)
        '等待中 · ${board.waiting(n.id).length} 个前置任务',
      ?hint,
      if (showList) board.lists[n.listId]!.name,
      if (f.planned != null) '计划 ${f.planned}',
      if (f.due != null) '截止 ${dueLabel(f)}',
      if (f.priority != 0) '${priorityNames[f.priority]}优先级',
      if (f.minutes != null) '${f.minutes} 分钟',
      if (f.tags.isNotEmpty) '#${f.tags}',
    ].join('   ·   ');
    return Material(
      color: selected ? mint : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: activate,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            4 + row.depth.clamp(0, 5) * 14.0,
            10,
            1,
            10,
          ),
          child: Row(
            children: [
              if (row.expandable)
                IconButton(
                  tooltip: collapsed ? '展开' : '折叠',
                  visualDensity: VisualDensity.compact,
                  onPressed: toggle,
                  icon: Icon(
                    collapsed ? Icons.chevron_right : Icons.expand_more,
                    size: 18,
                  ),
                )
              else
                const SizedBox(width: 32),
              if (board.isActive(n) || n.stage == Stage.done)
                Tooltip(
                  message: n.stage == Stage.done ? '撤销完成' : '标记完成',
                  child: Checkbox(
                    value: n.stage == Stage.done,
                    shape: const CircleBorder(),
                    visualDensity: VisualDensity.compact,
                    onChanged: (_) => perform(
                      n,
                      n.stage == Stage.done ? Command.undo : Command.complete,
                    ),
                  ),
                )
              else
                Icon(
                  n.stage == Stage.trash
                      ? Icons.delete_outline
                      : Icons.inventory_2_outlined,
                  size: 18,
                  color: muted,
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: ink,
                        fontSize: 15,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                  ],
                ),
              ),
              if (warnings.isNotEmpty)
                Tooltip(
                  message: warnings.join('\n'),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 18,
                    color: warning,
                  ),
                ),
              if (f.important)
                const Icon(
                  Icons.star_rounded,
                  size: 20,
                  color: Color(0xffce8708),
                ),
              if (p != null)
                Padding(
                  padding: const EdgeInsets.only(left: 5),
                  child: Text(
                    progressLabel(p),
                    style: const TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              PopupMenuButton<Command>(
                tooltip: '操作：${f.title}',
                iconSize: 20,
                icon: const Icon(Icons.more_horiz),
                onSelected: (c) => perform(n, c),
                itemBuilder: (_) => [
                  for (final c in commands(board, n))
                    PopupMenuItem(
                      value: c,
                      height: 38,
                      child: Row(
                        children: [
                          Icon(
                            c.icon,
                            size: 17,
                            color: c == Command.delete ? warning : muted,
                          ),
                          const SizedBox(width: 12),
                          Text(c.label),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskDetail extends StatelessWidget {
  const TaskDetail({
    super.key,
    required this.node,
    required this.board,
    required this.perform,
    required this.local,
    this.standalone = false,
    required this.openBlock,
  });
  final TaskNode node;
  final Board board;
  final TaskCallback perform;
  final DateTime Function(DateTime) local;
  final bool standalone;
  final ValueChanged<Block> openBlock;

  Future<void> open(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    try {
      if (uri != null &&
          ['https', 'http'].contains(uri.scheme) &&
          uri.host.isNotEmpty &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      /* error shown below */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('无法打开此网页链接')));
    }
  }

  Widget attribute(String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 76, child: Text(title, style: small)),
        Expanded(
          child: SelectableText(
            value,
            style: const TextStyle(fontSize: 13, color: ink),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final f = node.fields;
    final progress = board.progress(node.id);
    final warnings = f.conflicts(board.nodes[node.parentId]?.fields);
    final active = board.isActive(node);
    String when(int us) =>
        stamp(local(DateTime.fromMicrosecondsSinceEpoch(us, isUtc: true)));
    Widget button(Command c) => TextButton.icon(
      onPressed: () => perform(node, c),
      icon: Icon(c.icon, size: 17),
      label: Text(c.label),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 80),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                '任务详情',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (!standalone)
              IconButton(
                tooltip: '独立详情',
                icon: const Icon(Icons.open_in_full, size: 18),
                onPressed: () => perform(node, Command.expand),
              ),
            if (active) button(Command.edit),
          ],
        ),
        const SizedBox(height: 10),
        SelectableText(board.path(node.id), style: small),
        const SizedBox(height: 14),
        SelectableText(
          f.title,
          style: const TextStyle(
            fontSize: 21,
            color: ink,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (board.waiting(node.id).isNotEmpty)
          Text(
            '等待中 · ${board.waiting(node.id).map((id) => board.nodes[id]!.fields.title).join("、")}',
            style: const TextStyle(color: warning),
          ),
        if (node.stage != Stage.trash)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              button(Command.work),
              Text('实际 ${board.actual(node.id)} 分钟', style: small),
            ],
          ),
        if (progress != null) ...[
          Text('子任务进度  ${progressLabel(progress)}', style: small),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.$1 / progress.$2,
            color: accent,
            backgroundColor: line,
          ),
        ],
        if (active)
          Wrap(
            children: [
              button(Command.child),
              button(Command.move),
              button(Command.repeat),
              button(Command.depends),
              button(Command.alerts),
            ],
          ),
        if (active)
          Align(
            alignment: Alignment.centerLeft,
            child: button(Command.schedule),
          ),
        for (final e in board.linked(node.id))
          TextButton(
            onPressed: () => openBlock(e),
            child: Text(
              '${e.title} · ${e.label(board.settings)}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        if (node.stage == Stage.done) button(Command.undo),
        if (node.stage == Stage.archived || node.stage == Stage.trash)
          button(Command.restore),
        const Divider(color: line, height: 24),
        attribute('状态', ['未完成', '已完成', '未完成存档', '回收站'][node.stage.index]),
        if (node.stateUs != null) attribute('状态时间', when(node.stateUs!)),
        attribute('计划日期', f.planned ?? '未安排'),
        attribute('截止日期', f.due == null ? '未设置' : dueLabel(f)),
        for (final text in warnings)
          Text('⚠ $text', style: const TextStyle(color: warning)),
        attribute('优先级', priorityNames[f.priority]),
        attribute('重要', f.important ? '是' : '否'),
        attribute('预计耗时', f.minutes == null ? '未设置' : '${f.minutes} 分钟'),
        if (f.tags.isNotEmpty) attribute('标签', f.tags),
        if (f.notes.isNotEmpty) ...[
          const Divider(color: line, height: 24),
          const Text('备注', style: small),
          const SizedBox(height: 6),
          MarkdownBody(
            data: f.notes,
            selectable: true,
            imageBuilder: (uri, title, alt) => Text(alt ?? '图片'),
            onTapLink: (_, href, _) => open(context, href ?? ''),
          ),
        ],
        for (final link
            in f.links.split('\n').where((l) => l.trim().isNotEmpty))
          TextButton.icon(
            onPressed: () => open(context, link.trim()),
            icon: const Icon(Icons.link, size: 16),
            label: Text(link),
          ),
        const Divider(color: line, height: 24),
        attribute('创建时间', when(node.createdUs)),
        Wrap(
          children: [
            if (active) ...[button(Command.complete), button(Command.archive)],
            button(Command.history),
            if (commands(board, node).contains(Command.delete))
              button(Command.delete),
          ],
        ),
      ],
    );
  }
}
