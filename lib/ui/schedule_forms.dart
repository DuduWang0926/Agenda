part of 'inbox_page.dart';

const _palette = [
  0xff096d62,
  0xff3156be,
  0xff8247ac,
  0xffc03055,
  0xffab4b16,
  0xff455a64,
];

extension _Scheduling on _WorkspaceState {
  Future<bool?> futureChoice(Set<String> ids) async {
    final count = board.blocks.values
        .where(
          (e) =>
              ids.contains(e.taskId) &&
              e.future(widget.clock(), board.settings),
        )
        .length;
    if (count == 0) return false;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('还有 $count 个未来时间块'),
        content: const Text('取消时间块会删除关联日程。撤销完成或恢复任务时不会自动重建。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('返回'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('取消未来时间块'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('保留时间块'),
          ),
        ],
      ),
    );
  }

  Future<void> editBlock({
    Block? existing,
    TaskNode? task,
    DateTime? start,
  }) async {
    if (existing != null && board.membership[existing.id]?.feed == true) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(existing.title),
          content: Text(
            [
              '订阅日程 · 只读',
              existing.label(board.settings),
              existing.zone,
              existing.location,
              existing.notes,
            ].join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => sourceAlerts(existing.id!, [Signal.event]),
              child: const Text('本机提醒'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('关闭'),
            ),
          ],
        ),
      );
      return;
    }
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BlockForm(
        workspace: this,
        old: existing,
        task: task,
        start: start ?? day.date.add(const Duration(hours: 9)),
      ),
    );
    if (!mounted || result == null) return;
    final node = board.nodes[result];
    if (node != null) await perform(node, Command.expand);
  }

  Future<void> editCalendar([PlannerCalendar? old]) async {
    var name = old?.name ?? '', color = old?.color ?? _palette[1];
    final result = await showDialog<PlannerCalendar>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) => AlertDialog(
          title: Text(old == null ? '新建日历' : '编辑日历'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: '日历名称'),
                  onChanged: (v) => name = v,
                ),
                Wrap(
                  children: [
                    for (final c in _palette)
                      IconButton(
                        onPressed: () => refresh(() => color = c),
                        icon: Icon(
                          c == color ? Icons.check_circle : Icons.circle,
                          color: Color(c),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                ctx,
                PlannerCalendar(
                  name,
                  color,
                  id: old?.id,
                  version: old?.version ?? 0,
                  visible: old?.visible ?? true,
                ),
              ),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (result != null) {
      try {
        await store.saveCalendar(result);
      } catch (e) {
        notify(messageFor(e));
      }
    }
  }
}

class _BlockForm extends StatefulWidget {
  const _BlockForm({
    required this.workspace,
    required this.start,
    this.old,
    this.task,
  });
  final _WorkspaceState workspace;
  final DateTime start;
  final Block? old;
  final TaskNode? task;
  @override
  State<_BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends State<_BlockForm> {
  _WorkspaceState get w => widget.workspace;
  Block? get old => widget.old;
  late final initialTask = widget.task ?? w.board.nodes[old?.taskId];
  late String title = old?.title ?? initialTask?.fields.title ?? '',
      place = old?.location ?? '',
      notes = old?.notes ?? '',
      zone = old?.zone ?? w.board.settings.zone;
  late String cal =
      old?.calendarId ??
      w.board.calendars.where((c) => c.visible).firstOrNull?.id ??
      'personal';
  late String? task = initialTask?.id;
  late bool all = old?.allDay ?? false;
  late int? color = old?.color;
  late final start = TextEditingController(
    text: old?.start ?? minuteLabel(widget.start),
  );
  late final end = TextEditingController(
    text:
        old?.end ??
        minuteLabel(
          widget.start.add(
            Duration(minutes: initialTask?.fields.minutes ?? 60),
          ),
        ),
  );
  bool sync = false, busy = false;
  String? error;
  @override
  void dispose() {
    start.dispose();
    end.dispose();
    super.dispose();
  }

  Future<void> submit({bool remove = false}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final scope = old != null && w.board.membership.containsKey(old!.id)
          ? await chooseScope(context)
          : Scope.once;
      if (!mounted || scope == null) return;
      if (remove) {
        if (!await confirm(
              context,
              '删除日程',
              scope == Scope.once
                  ? '只删除这个时间块，保留关联任务和其他日程。'
                  : '删除选定范围的日程，保留关联任务。',
              '删除',
            ) ||
            !mounted) {
          return;
        }
        await w.store.removeBlock(old!, scope: scope);
      } else {
        final block = Block(
          title,
          start.text.trim(),
          end.text.trim(),
          id: old?.id,
          version: old?.version ?? 0,
          calendarId: cal,
          zone: zone.trim(),
          allDay: all,
          taskId: task,
          location: place,
          notes: notes,
          color: color,
        );
        await w.store.saveBlock(block, syncPlan: sync, scope: scope);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => error = messageFor(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void setEndpoint(TextEditingController field, DateTime value) {
    final previous = DateTime.tryParse(start.text);
    final finish = DateTime.tryParse(end.text);
    String format(DateTime v) => all ? calendarDay(v) : minuteLabel(v);
    if (w.mobile &&
        field == start &&
        previous != null &&
        finish != null &&
        finish.isAfter(previous)) {
      // Move both endpoints in wall-clock time, including across midnight.
      DateTime wall(DateTime d) =>
          DateTime.utc(d.year, d.month, d.day, d.hour, d.minute);
      end.text = format(value.add(wall(finish).difference(wall(previous))));
    }
    field.text = format(value);
  }

  Future<void> pickEndpoint(
    TextEditingController c, {
    bool timeOnly = false,
  }) async {
    final initial = DateTime.tryParse(c.text) ?? widget.start;
    final date = timeOnly
        ? initial
        : await showDatePicker(
            context: context,
            currentDate: w.day.date,
            initialDate: initial.year < 1 || initial.year > 9999
                ? widget.start
                : initial,
            firstDate: DateTime(1),
            lastDate: DateTime(9999, 12, 31),
          );
    if (date == null || !mounted) return;
    var time = TimeOfDay.fromDateTime(initial);
    if (!all && (!w.mobile || timeOnly)) {
      final picked = await showTimePicker(context: context, initialTime: time);
      if (picked == null || !mounted) return;
      time = picked;
    }
    setEndpoint(
      c,
      DateTime.utc(
        date.year,
        date.month,
        date.day,
        all ? 0 : time.hour,
        all ? 0 : time.minute,
      ),
    );
  }

  Widget timeField(TextEditingController c, String label) => TextField(
    controller: c,
    readOnly: w.mobile,
    onTap: w.mobile ? () => pickEndpoint(c, timeOnly: !all) : null,
    decoration: InputDecoration(
      labelText: label,
      hintText: all ? 'YYYY-MM-DD' : 'YYYY-MM-DD HH:mm',
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '选择$label日期',
            icon: const Icon(Icons.calendar_month),
            onPressed: () => pickEndpoint(c),
          ),
          if (w.mobile && !all)
            IconButton(
              tooltip: '选择$label时间',
              icon: const Icon(Icons.schedule),
              onPressed: () => pickEndpoint(c, timeOnly: true),
            ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final b = w.board;
    final node = b.nodes[task];
    const gap = SizedBox(height: 16);
    return AlertDialog(
      insetPadding: w.mobile
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 24)
          : null,
      title: Text(old == null ? '新建日程' : '编辑日程'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: title,
                autofocus: !w.mobile || title.isEmpty,
                decoration: const InputDecoration(labelText: '日程标题'),
                onChanged: (v) => title = v,
              ),
              gap,
              DropdownButtonFormField<String>(
                initialValue: cal,
                isExpanded: true,
                decoration: const InputDecoration(labelText: '所属日历'),
                items: [
                  for (final c in b.calendars)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(
                        '${c.name}${c.visible ? "" : "（已隐藏）"}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => cal = v!,
              ),
              if (old != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      await w.repeatPanel(
                        old!.id!,
                        old!.start.substring(0, 10),
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.repeat),
                    label: const Text('重复设置 · 使用已保存的日程'),
                  ),
                ),
              if (old != null)
                TextButton.icon(
                  onPressed: () => w.sourceAlerts(old!.id!, [Signal.event]),
                  icon: const Icon(Icons.notifications_none),
                  label: const Text('本次日程提醒'),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('全天'),
                value: all,
                onChanged: (v) => setState(() {
                  all = v;
                  final a = DateTime.tryParse(start.text) ?? widget.start;
                  final z = DateTime.tryParse(end.text) ?? a;
                  start.text = all ? calendarDay(a) : '${calendarDay(a)} 09:00';
                  end.text = all
                      ? calendarDay(
                          DateTime.utc(
                            z.year,
                            z.month,
                            z.day +
                                (z.hour == 0 &&
                                        z.minute == 0 &&
                                        calendarDay(a) != calendarDay(z)
                                    ? 0
                                    : 1),
                          ),
                        )
                      : '${calendarDay(DateTime.utc(z.year, z.month, z.day - 1))} 10:00';
                }),
              ),
              timeField(start, '开始'),
              if (w.mobile && !all)
                Wrap(
                  spacing: 4,
                  children: [
                    for (final minutes in [15, 30, 60, 90])
                      TextButton(
                        onPressed: () {
                          final d = DateTime.parse(start.text);
                          setEndpoint(
                            end,
                            DateTime.utc(
                              d.year,
                              d.month,
                              d.day,
                              d.hour,
                              d.minute + minutes,
                            ),
                          );
                        },
                        child: Text('$minutes 分钟'),
                      ),
                  ],
                ),
              gap,
              timeField(end, all ? '结束日期（不含当天）' : '结束'),
              gap,
              if (!all) ...[
                TextFormField(
                  initialValue: zone,
                  decoration: const InputDecoration(
                    labelText: '时区',
                    hintText: '留空固定开始日的本机偏移，或输入 Asia/Shanghai',
                  ),
                  onChanged: (v) => zone = v,
                ),
                gap,
              ],
              DropdownButtonFormField<String>(
                initialValue: task ?? '',
                isExpanded: true,
                decoration: const InputDecoration(labelText: '关联任务'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('独立日程')),
                  for (final n in b.nodes.values)
                    if (b.isActive(n) || n.id == old?.taskId)
                      DropdownMenuItem(
                        value: n.id,
                        child: Text(
                          b.path(n.id),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                ],
                onChanged: (v) => setState(() {
                  task = v == '' ? null : v;
                  sync = false;
                }),
              ),
              if (node != null) ...[
                if (b.isActive(node))
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('同步调整计划日期'),
                    subtitle: Text(
                      '原计划 ${node.fields.planned ?? "未安排"} · 首次排期且无计划时自动填入',
                    ),
                    value: sync,
                    onChanged: (v) => setState(() => sync = v!),
                  ),
                if (old?.taskId == task)
                  TextButton(
                    onPressed: () => Navigator.pop(context, task),
                    child: const Text('打开关联任务'),
                  ),
              ],
              gap,
              TextFormField(
                initialValue: place,
                decoration: const InputDecoration(labelText: '地点'),
                onChanged: (v) => place = v,
              ),
              gap,
              TextFormField(
                initialValue: notes,
                decoration: const InputDecoration(labelText: '日程备注'),
                maxLines: 2,
                onChanged: (v) => notes = v,
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('跟随日历'),
                    selected: color == null,
                    onSelected: (_) => setState(() => color = null),
                  ),
                  for (final c in _palette)
                    IconButton(
                      onPressed: () => setState(() => color = c),
                      icon: Icon(
                        c == color ? Icons.check_circle : Icons.circle,
                        color: Color(c),
                      ),
                    ),
                ],
              ),
              if (error != null)
                Text(error!, style: TextStyle(color: context.warning)),
            ],
          ),
        ),
      ),
      actions: [
        if (old != null)
          TextButton(
            onPressed: busy ? null : () => submit(remove: true),
            child: Text('删除日程', style: TextStyle(color: context.warning)),
          ),
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: busy ? null : submit,
          child: const Text('保存日程'),
        ),
      ],
    );
  }
}
