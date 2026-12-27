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
  expand('任务详情', Icons.view_sidebar_outlined);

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
      if (showList && !board.lists[n.listId]!.inbox)
        board.lists[n.listId]!.name,
      if (f.planned != null) '计划 ${f.planned}',
      if (f.due != null) '截止 ${dueLabel(f)}',
      if (f.priority != 0) '${priorityNames[f.priority]}优先级',
      if (f.minutes != null) '${f.minutes} 分钟',
      if (f.tags.isNotEmpty) '#${f.tags}',
    ].join('   ·   ');
    return Material(
      color: selected ? mint : Colors.transparent,
      clipBehavior: Clip.antiAlias,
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
    required this.saveInline,
    required this.today,
    required this.openBlock,
  });
  final TaskNode node;
  final Board board;
  final TaskCallback perform;
  final DateTime Function(DateTime) local;
  final Future<void> Function(TaskNode, TaskFields) saveInline;
  final DateTime today;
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

  Widget attribute(String title, String value, [Widget? control]) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 76, child: Text(title, style: small)),
        Expanded(
          child:
              control ??
              SelectableText(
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
    Future<void> update({
      String? title,
      int? priority,
      bool? important,
      String? minutes,
      String? due,
      String? time,
    }) {
      final date = due == '' ? null : due ?? f.due;
      final clock = date == null || time == '' ? null : time ?? f.dueTime;
      final zone = board.settings.zone;
      return saveInline(
        node,
        TaskFields(
          title ?? f.title,
          planned: f.planned,
          due: date,
          dueTime: clock,
          zone: clock == null
              ? null
              : f.zone ?? (zone.isEmpty ? deviceZone(date, clock) : zone),
          priority: priority ?? f.priority,
          important: important ?? f.important,
          minutes: minutes == null
              ? f.minutes
              : minutes.isEmpty
              ? null
              : int.tryParse(minutes) ?? 0,
          tags: f.tags,
          notes: f.notes,
          links: f.links,
        ),
      );
    }

    Widget menu(
      String label,
      List<String> choices,
      void Function(int) choose,
    ) => PopupMenuButton<int>(
      position: PopupMenuPosition.under,
      onSelected: choose,
      itemBuilder: (_) => [
        for (var i = 0; i < choices.length; i++)
          PopupMenuItem(value: i, child: Text(choices[i])),
      ],
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: ink),
            ),
          ),
          const Icon(Icons.expand_more, size: 16, color: muted),
        ],
      ),
    );
    Widget dateField(bool plan) {
      final value = plan ? f.planned : f.due;
      final label = plan
          ? value ?? '未安排'
          : value == null
          ? '未设置'
          : dueLabel(f);
      return attribute(
        plan ? '计划日期' : '截止日期',
        label,
        !active
            ? null
            : menu(
                label,
                [
                  '选择日期',
                  '今天',
                  '明天',
                  if (!plan) '设置截止时间',
                  if (!plan && f.dueTime != null) '清除时间',
                  '清除日期',
                ],
                (index) async {
                  String? date = value;
                  if (index == 0 || (index == 3 && !plan && date == null)) {
                    final result = await showDatePicker(
                      context: context,
                      currentDate: today,
                      initialDate: date == null ? today : parseDay(date),
                      firstDate: DateTime(1),
                      lastDate: DateTime(9999, 12, 31),
                    );
                    if (result == null || !context.mounted) return;
                    date = calendarDay(result);
                  }
                  if (index == 1 || index == 2) {
                    date = calendarDay(
                      DateTime(today.year, today.month, today.day + index - 1),
                    );
                  }
                  if (plan) {
                    await saveInline(
                      node,
                      f.withPlan(index == 3 ? null : date),
                    );
                  } else if (index == 3) {
                    final result = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(
                        DateTime.parse('${date}T${f.dueTime ?? "09:00"}'),
                      ),
                    );
                    if (result != null) {
                      await update(
                        due: date,
                        time:
                            '${result.hour.toString().padLeft(2, "0")}:${result.minute.toString().padLeft(2, "0")}',
                      );
                    }
                  } else if (index == 4 && f.dueTime != null) {
                    await update(time: '');
                  } else {
                    await update(due: index >= 4 ? '' : date);
                  }
                },
              ),
      );
    }

    const heading = TextStyle(
      fontSize: 21,
      color: ink,
      fontWeight: FontWeight.bold,
    );
    Widget group(List<Widget> items) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    );

    Widget check(TaskNode task) {
      final done = task.stage == Stage.done;
      return IconButton(
        tooltip: done ? '撤销完成' : '标记完成',
        icon: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked),
        color: done ? accent : muted,
        onPressed: done || board.isActive(task)
            ? () => perform(task, done ? Command.undo : Command.complete)
            : null,
      );
    }

    final children = board.children[node.id] ?? const <TaskNode>[];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 10, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  '任务详情',
                  style: TextStyle(
                    fontSize: 16,
                    color: ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (active) button(Command.edit),
              const CloseButton(),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            children: [
              group([
                SelectableText(board.path(node.id), style: small),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (active || node.stage == Stage.done) check(node),
                    Expanded(
                      child: active
                          ? _InlineText(
                              key: ValueKey((node.id, 'title')),
                              value: f.title,
                              style: heading,
                              save: (text) => update(title: text),
                            )
                          : SelectableText(
                              f.title,
                              style: heading.copyWith(
                                decoration: node.stage == Stage.done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                    ),
                    IconButton(
                      tooltip: f.important ? '取消重要' : '标为重要',
                      onPressed: active
                          ? () => update(important: !f.important)
                          : null,
                      icon: Icon(
                        f.important ? Icons.star : Icons.star_border,
                        color: f.important ? const Color(0xffbd7818) : muted,
                      ),
                    ),
                  ],
                ),
                for (final child in children)
                  if (board.isActive(child) || child.stage == Stage.done)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      minLeadingWidth: 0,
                      leading: check(child),
                      title: Text(
                        child.fields.title,
                        style: TextStyle(
                          decoration: child.stage == Stage.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 18),
                      onTap: () => perform(child, Command.expand),
                    ),
                if (active)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: button(Command.child),
                  ),
                if (board.waiting(node.id).isNotEmpty)
                  Text(
                    '等待中 · ${board.waiting(node.id).map((id) => board.nodes[id]!.fields.title).join("、")}',
                    style: const TextStyle(color: warning),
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
              ]),
              group([
                if (node.stage != Stage.trash)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      button(Command.work),
                      Text('实际 ${board.actual(node.id)} 分钟', style: small),
                    ],
                  ),
                if (active)
                  Wrap(
                    children: [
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
              ]),
              group([
                attribute(
                  '状态',
                  ['未完成', '已完成', '未完成存档', '回收站'][node.stage.index],
                  active || node.stage == Stage.done
                      ? menu(
                          active ? '未完成' : '已完成',
                          ['未完成', '已完成', if (active) '未完成存档'],
                          (i) {
                            if (i != node.stage.index) {
                              perform(
                                node,
                                [
                                  Command.undo,
                                  Command.complete,
                                  Command.archive,
                                ][i],
                              );
                            }
                          },
                        )
                      : null,
                ),
                if (node.stateUs != null)
                  attribute('状态时间', when(node.stateUs!)),
                dateField(true),
                dateField(false),
                for (final text in warnings)
                  Text('⚠ $text', style: const TextStyle(color: warning)),
                attribute(
                  '优先级',
                  priorityNames[f.priority],
                  active
                      ? menu(priorityNames[f.priority], priorityNames, (i) {
                          if (i != f.priority) update(priority: i);
                        })
                      : null,
                ),
                attribute(
                  '重要',
                  f.important ? '是' : '否',
                  active
                      ? menu(f.important ? '是' : '否', ['否', '是'], (i) {
                          if ((i == 1) != f.important) {
                            update(important: i == 1);
                          }
                        })
                      : null,
                ),
                attribute(
                  '预计耗时',
                  f.minutes == null ? '未设置' : '${f.minutes} 分钟',
                  active
                      ? _InlineText(
                          key: ValueKey((node.id, 'minutes')),
                          value: f.minutes?.toString() ?? '',
                          save: (text) => update(minutes: text),
                        )
                      : null,
                ),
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
              ]),
              group([
                attribute('创建时间', when(node.createdUs)),
                Wrap(
                  children: [
                    if (active) ...[
                      button(Command.complete),
                      button(Command.archive),
                    ],
                    button(Command.history),
                    if (commands(board, node).contains(Command.delete))
                      button(Command.delete),
                  ],
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _InlineText extends StatefulWidget {
  const _InlineText({
    super.key,
    required this.value,
    required this.save,
    this.style,
  });
  final String value;
  final TextStyle? style;
  final Future<void> Function(String) save;
  @override
  State<_InlineText> createState() => _InlineTextState();
}

class _InlineTextState extends State<_InlineText> {
  late final controller = TextEditingController(text: widget.value);
  final focus = FocusNode();
  @override
  void initState() {
    super.initState();
    focus.addListener(onFocus);
  }

  @override
  void didUpdateWidget(_InlineText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !focus.hasFocus) {
      controller.text = widget.value;
    }
  }

  void onFocus() async {
    if (focus.hasFocus) return;
    final value = controller.text.trim();
    if (value != widget.value) await widget.save(value);
    if (mounted && !focus.hasFocus) controller.text = widget.value;
  }

  @override
  void dispose() {
    focus.removeListener(onFocus);
    focus.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = widget.style == null;
    return TextField(
      controller: controller,
      focusNode: focus,
      onTapOutside: (_) => focus.unfocus(),
      keyboardType: minutes ? TextInputType.number : TextInputType.text,
      maxLines: minutes ? 1 : null,
      textInputAction: TextInputAction.done,
      style: widget.style ?? const TextStyle(fontSize: 13, color: ink),
      decoration: InputDecoration(
        isCollapsed: true,
        hintText: minutes ? '未设置' : '任务标题',
        suffixText: minutes ? ' 分钟' : null,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: accent),
        ),
      ),
    );
  }
}
