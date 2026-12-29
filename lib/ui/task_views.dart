import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/tasks.dart';
import 'navigation.dart';
import '../platform/feeds.dart' show localTest;

const taskCorners = BorderRadius.all(Radius.circular(5));

enum Command {
  star('标为重要', Icons.star_border),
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
  attachments('附件', Icons.attach_file),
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
  Command.attachments,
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
    final accent = Theme.of(context).colorScheme.primary;
    final n = row.node, f = n.fields, p = board.progress(n.id);
    final done = n.stage == Stage.done;
    final taskAccent = done
        ? Color.lerp(
            accent,
            context.dark ? const Color(0xffa0b2c6) : const Color(0xff697783),
            .88,
          )!
        : accent;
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
    List<PopupMenuEntry<Command>> items() => [
      for (final c in [
        if (board.isActive(n)) Command.star,
        ...commands(board, n),
      ])
        PopupMenuItem(
          value: c,
          height: 38,
          child: Row(
            children: [
              Icon(
                c.icon,
                size: 17,
                color: c == Command.delete ? context.warning : context.muted,
              ),
              const SizedBox(width: 12),
              Text(c == Command.star && f.important ? '取消重要' : c.label),
            ],
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: GestureDetector(
        onSecondaryTapDown: (details) async {
          final overlay =
              Overlay.of(context).context.findRenderObject()! as RenderBox;
          final point = overlay.globalToLocal(details.globalPosition);
          final action = await showMenu<Command>(
            context: context,
            position: RelativeRect.fromRect(
              point & Size.zero,
              Offset.zero & overlay.size,
            ),
            items: items(),
          );
          if (context.mounted && action != null) perform(n, action);
        },
        child: Material(
          color: selected
              ? Color.alphaBlend(accent.withValues(alpha: .14), context.panel)
              : done
              ? context.dark
                    ? const Color(0xeb232a33)
                    : const Color(0xe0ffffff)
              : context.dark
              ? const Color(0xfa272e37)
              : const Color(0xf2ffffff),
          elevation: 0.6,
          shadowColor: const Color(0x55202020),
          clipBehavior: Clip.antiAlias,
          borderRadius: taskCorners,
          child: InkWell(
            onTap: activate,
            hoverColor: context.dark
                ? const Color(0xff37414f)
                : const Color(0xfff5f7fc),
            borderRadius: taskCorners,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: EdgeInsets.fromLTRB(
                4 + row.depth.clamp(0, 5) * 14.0,
                2,
                1,
                2,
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
                    const SizedBox(width: 6),
                  if (board.isActive(n) || n.stage == Stage.done)
                    Tooltip(
                      message: n.stage == Stage.done ? '撤销完成' : '标记完成',
                      child: Checkbox(
                        value: done,
                        activeColor: taskAccent,
                        shape: const CircleBorder(),
                        side: BorderSide(color: accent, width: 1.5),
                        visualDensity: VisualDensity.compact,
                        onChanged: (_) => perform(
                          n,
                          n.stage == Stage.done
                              ? Command.undo
                              : Command.complete,
                        ),
                      ),
                    )
                  else
                    Icon(
                      n.stage == Stage.trash
                          ? Icons.delete_outline
                          : Icons.inventory_2_outlined,
                      size: 18,
                      color: context.muted,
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
                            color: n.stage == Stage.done
                                ? context.muted
                                : context.ink,
                            decoration: n.stage == Stage.done
                                ? TextDecoration.lineThrough
                                : null,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.small.copyWith(height: 1.35),
                          ),
                      ],
                    ),
                  ),
                  if (warnings.isNotEmpty)
                    Tooltip(
                      message: warnings.join('\n'),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: context.warning,
                      ),
                    ),
                  if (board.isActive(n) || f.important)
                    IconButton(
                      tooltip: f.important ? '取消重要' : '标为重要',
                      onPressed: board.isActive(n)
                          ? () => perform(n, Command.star)
                          : null,
                      icon: Icon(
                        f.important
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 23,
                        color: f.important ? taskAccent : context.muted,
                      ),
                    ),
                  if (p != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text(
                        board.settings.weighted
                            ? '${(100 * p.$1 / p.$2).round()}%'
                            : progressLabel(p),
                        style: TextStyle(
                          color: taskAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  PopupMenuButton<Command>(
                    tooltip: '操作：${f.title}',
                    iconSize: 20,
                    icon: const Icon(Icons.more_horiz),
                    onSelected: (c) => perform(n, c),
                    itemBuilder: (_) => items(),
                  ),
                ],
              ),
            ),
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
    required this.addChild,
    required this.childRequest,
    required this.today,
    required this.openBlock,
    this.close,
  });
  final Future<void> Function(TaskNode, String) addChild;
  final int childRequest;
  final TaskNode node;
  final Board board;
  final TaskCallback perform;
  final DateTime Function(DateTime) local;
  final Future<void> Function(TaskNode, TaskFields) saveInline;
  final DateTime today;
  final ValueChanged<Block> openBlock;
  final VoidCallback? close;

  Future<void> open(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    try {
      if (!localTest &&
          uri != null &&
          ['https', 'http'].contains(uri.scheme) &&
          uri.host.isNotEmpty &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      /* error shown below */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(localTest ? '离线测试中，已停用外部链接' : '无法打开此网页链接'),
        ),
      );
    }
  }

  Widget attribute(
    BuildContext context,
    String title,
    String value, [
    Widget? control,
  ]) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 76, child: Text(title, style: context.small)),
        Expanded(
          child:
              control ??
              SelectableText(
                value,
                style: TextStyle(fontSize: 13, color: context.ink),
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
              style: TextStyle(fontSize: 13, color: context.ink),
            ),
          ),
          Icon(Icons.expand_more, size: 16, color: context.muted),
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
        context,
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

    final heading = TextStyle(
      fontSize: 21,
      color: context.ink,
      fontWeight: FontWeight.bold,
    );
    Widget group(List<Widget> items) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: context.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: context.line),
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
        color: done ? Theme.of(context).colorScheme.primary : context.muted,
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
              Expanded(
                child: Text(
                  '任务详情',
                  style: TextStyle(
                    fontSize: 16,
                    color: context.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (active) button(Command.edit),
              CloseButton(onPressed: close),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                group([
                  SelectableText(board.path(node.id), style: context.small),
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
                          color: f.important
                              ? Theme.of(context).colorScheme.primary
                              : context.muted,
                        ),
                      ),
                    ],
                  ),
                  for (final child in children)
                    if (board.isActive(child) || child.stage == Stage.done)
                      Row(
                        key: ValueKey(child.id),
                        children: [
                          check(child),
                          Expanded(
                            child: board.isActive(child)
                                ? _InlineText(
                                    key: ValueKey(('rename', child.id)),
                                    value: child.fields.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: context.ink,
                                    ),
                                    save: (text) async {
                                      if (text.isNotEmpty) {
                                        await saveInline(
                                          child,
                                          child.fields.withTitle(text),
                                        );
                                      }
                                    },
                                  )
                                : Text(
                                    child.fields.title,
                                    style: TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      color: context.muted,
                                    ),
                                  ),
                          ),
                          IconButton(
                            tooltip: '打开子任务：${child.fields.title}',
                            icon: const Icon(Icons.chevron_right, size: 19),
                            onPressed: () => perform(child, Command.expand),
                          ),
                        ],
                      ),
                  if (active)
                    _ChildInput(
                      key: ValueKey(('add', node.id)),
                      request: childRequest,
                      save: (text) => addChild(node, text),
                    ),
                  if (board.waiting(node.id).isNotEmpty)
                    Text(
                      '等待中 · ${board.waiting(node.id).map((id) => board.nodes[id]!.fields.title).join("、")}',
                      style: TextStyle(color: context.warning),
                    ),
                  if (progress != null) ...[
                    Text(
                      '子任务进度  ${progressLabel(progress)}${board.settings.weighted ? " 分钟" : ""}',
                      style: context.small,
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: progress.$1 / progress.$2,
                      color: Theme.of(context).colorScheme.primary,
                      backgroundColor: context.line,
                    ),
                  ],
                ]),
                if (active)
                  group([
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(
                        Icons.wb_sunny_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        f.planned == calendarDay(today)
                            ? '从“我的一天”移除'
                            : '添加到“我的一天”',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      onTap: () => perform(
                        node,
                        f.planned == calendarDay(today)
                            ? Command.clear
                            : Command.today,
                      ),
                    ),
                  ]),
                group([
                  if (node.stage != Stage.trash)
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        button(Command.work),
                        Text(
                          '实际 ${board.actual(node.id)} 分钟',
                          style: context.small,
                        ),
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
                    context,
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
                    attribute(context, '状态时间', when(node.stateUs!)),
                  dateField(true),
                  dateField(false),
                  for (final text in warnings)
                    Text('⚠ $text', style: TextStyle(color: context.warning)),
                  attribute(
                    context,
                    '优先级',
                    priorityNames[f.priority],
                    active
                        ? menu(priorityNames[f.priority], priorityNames, (i) {
                            if (i != f.priority) update(priority: i);
                          })
                        : null,
                  ),
                  attribute(
                    context,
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
                    context,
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
                  if (f.tags.isNotEmpty) attribute(context, '标签', f.tags),
                  if (f.notes.isNotEmpty) ...[
                    Divider(color: context.line, height: 24),
                    Text('备注', style: context.small),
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
                  attribute(context, '创建时间', when(node.createdUs)),
                  Wrap(
                    children: [
                      if (active) ...[
                        button(Command.complete),
                        button(Command.archive),
                      ],
                      button(Command.attachments),
                      button(Command.history),
                      if (commands(board, node).contains(Command.delete))
                        button(Command.delete),
                    ],
                  ),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChildInput extends StatefulWidget {
  const _ChildInput({super.key, required this.request, required this.save});
  final int request;
  final Future<void> Function(String) save;
  @override
  State<_ChildInput> createState() => _ChildInputState();
}

class _ChildInputState extends State<_ChildInput> {
  final controller = TextEditingController();
  final focus = FocusNode();
  bool busy = false, failed = false;
  void focusInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      focus.requestFocus();
      Scrollable.ensureVisible(context, alignment: 0.35);
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.request != 0) focusInput();
  }

  @override
  void didUpdateWidget(_ChildInput old) {
    super.didUpdateWidget(old);
    if (widget.request != 0 && old.request != widget.request) {
      focusInput();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final text = controller.text.trim();
    if (text.isEmpty || busy) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await widget.save(text);
      if (mounted) controller.clear();
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() => busy = false);
        focus.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (_, value, _) => TextField(
      key: const ValueKey('new-child'),
      controller: controller,
      focusNode: focus,
      readOnly: busy,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.done,
      onEditingComplete: () {},
      onSubmitted: (_) => submit(),
      style: TextStyle(fontSize: 14, color: context.ink),
      decoration: InputDecoration(
        hintText: '添加子任务',
        errorText: failed ? '保存失败，请重试' : null,
        hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
        prefixIconConstraints: const BoxConstraints.tightFor(
          width: 40,
          height: 40,
        ),
        prefixIcon: Icon(
          value.text.isEmpty ? Icons.add : Icons.radio_button_unchecked,
          size: 19,
        ),
        suffixIcon: value.text.trim().isEmpty
            ? null
            : IconButton(
                tooltip: '确认添加子任务',
                onPressed: busy ? null : submit,
                icon: const Icon(Icons.keyboard_return, size: 18),
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    ),
  );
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
      style: widget.style ?? TextStyle(fontSize: 13, color: context.ink),
      decoration: InputDecoration(
        isCollapsed: true,
        hintText: minutes ? '未设置' : '任务标题',
        suffixText: minutes ? ' 分钟' : null,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}
