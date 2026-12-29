part of 'inbox_page.dart';

String durationText(int n) {
  if (n < 0) return '−${durationText(-n)}';
  return [
    if (n >= 60) '${n ~/ 60} 小时',
    if (n % 60 != 0 || n == 0) '${n % 60} 分钟',
  ].join(' ');
}

extension _ExecutionUI on _WorkspaceState {
  Future<void> configureDesktop() async {
    if (mobile) return syncAndroid();
    final r = board.routine;
    try {
      final flags =
          await _WorkspaceState.desktop.invokeMethod<int>(
            'configure',
            '${r.enabled ? 1 : 0}${r.key}',
          ) ??
          0;
      if (!mounted) return;
      desktopStatus = flags;
      repaint();
      if (flags != 0) notify(desktopWarning);
    } on MissingPluginException {
      return;
    } catch (_) {
      if (mounted) {
        desktopStatus = 3;
        repaint();
      }
    }
  }

  String get desktopWarning => mobile
      ? (desktopStatus == 0 ? '' : '通知权限未开启，请在系统设置中允许 Agenda 通知')
      : [
          if (desktopStatus & 1 != 0) '全局快捷键注册失败，请更换组合',
          if (desktopStatus & 2 != 0) '系统通知可能受限，请检查 Windows 通知权限和勿扰模式',
        ].join(' · ');
  Future<void> capture() async {
    if (capturing) return;
    capturing = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          insetPadding: mobile
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 24)
              : null,
          title: const Text('快速添加到总任务'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Composer(
                today: day.date,
                add: (title, due) async {
                  if (due == null) {
                    await store.add(title);
                  } else {
                    await store.createTask(TaskFields(title.value, due: due));
                  }
                },
                onSaved: () => Navigator.pop(ctx),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
          ],
        ),
      );
    } finally {
      capturing = false;
    }
  }

  Future<void> deliverAlerts() async {
    delivering = true;
    try {
      if (mobile) await syncAndroid();
      final due = await store.claimAlerts();
      if (!mounted) return;
      pending = DayView(
        board,
        widget.clock(),
      ).alerts.where((a) => a.time.isAfter(widget.clock())).toList();
      if (due.isEmpty) return;
      delivered.addAll(due);
      repaint();
      final text = due.map((e) => e.title).join('\n');
      bool sent = mobile && desktopStatus == 0;
      if (!mobile) {
        try {
          sent =
              await _WorkspaceState.desktop.invokeMethod<bool>(
                'notify',
                text,
              ) ??
              false;
        } catch (_) {}
      }
      if (!mounted) return;
      if (!sent) {
        desktopStatus |= 2;
        repaint();
      }
      notices.currentState
        ?..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(sent ? text : '$text\n$desktopWarning'),
            action: SnackBarAction(label: '查看提醒', onPressed: showAlerts),
          ),
        );
    } catch (e) {
      notify(messageFor(e));
    } finally {
      delivering = false;
    }
  }

  VoidCallback? alertTask(AlertItem item) {
    if (!item.id.startsWith('plan:') && !item.id.startsWith('due:')) {
      return null;
    }
    final task = board.nodes[item.id.substring(item.id.indexOf(':') + 1)];
    return task == null ? null : () => perform(task, Command.expand);
  }

  Future<void> showAlerts() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) => AlertDialog(
          title: const Text('提醒中心'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (desktopWarning.isNotEmpty)
                    Text(
                      desktopWarning,
                      style: TextStyle(color: context.warning),
                    ),
                  if (lastShown != null)
                    Text(
                      'Windows 最近显示 · ${minuteLabel(local(lastShown!))}',
                      style: context.small,
                    ),
                  if (delivered.isEmpty) Text('暂无新提醒', style: context.small),
                  for (final item in delivered.reversed)
                    ListTile(
                      onTap: alertTask(item),
                      title: Text(item.title),
                      subtitle: Text(minuteLabel(local(item.time))),
                      trailing: PopupMenuButton<int>(
                        tooltip: '稍后或关闭',
                        onSelected: (n) async {
                          try {
                            if (n > 0) await store.snooze(item, n);
                          } catch (e) {
                            notify(messageFor(e));
                          }
                          delivered.remove(item);
                          if (mounted) repaint();
                          if (ctx.mounted) refresh(() {});
                        },
                        itemBuilder: (_) => [
                          for (final n in [5, 15, 60, 0])
                            PopupMenuItem(
                              value: n,
                              child: Text(n == 0 ? '关闭本次' : '$n 分钟后提醒'),
                            ),
                        ],
                      ),
                    ),
                  const Divider(),
                  Text('接下来', style: context.small),
                  for (final item
                      in pending
                          .where((e) => e.time.isAfter(widget.clock()))
                          .take(12))
                    ListTile(
                      onTap: alertTask(item),
                      title: Text(item.title),
                      subtitle: Text(minuteLabel(local(item.time))),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }

  Widget routineSettings() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        mobile ? '专注容量和提醒' : '专注容量、快捷键和提醒',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 17,
          color: context.ink,
        ),
      ),
      Text(
        mobile
            ? '每日 ${durationText(board.routine.capacity)} · 提醒${board.routine.enabled ? "已开启" : "已关闭"}'
            : '每日 ${durationText(board.routine.capacity)} · ${board.routine.key.isEmpty ? "快捷键关闭" : board.routine.key} · 提醒${board.routine.enabled ? "已开启" : "已关闭"}',
        style: context.small,
      ),
      if (desktopWarning.isNotEmpty)
        Text(desktopWarning, style: TextStyle(color: context.warning)),
      OutlinedButton.icon(
        onPressed: configureRoutine,
        icon: const Icon(Icons.tune),
        label: const Text('调整执行设置'),
      ),
      if (board.routine.enabled)
        TextButton(onPressed: showAlerts, child: const Text('提醒中心')),
    ],
  );
  Future<void> configureRoutine() async {
    final r = board.routine;
    var capacity = '${r.capacity}',
        key = r.key,
        enabled = r.enabled,
        clock = r.clock,
        advance = '${r.advance}';
    final disabled = {...r.disabled};
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) {
          Widget field(
            String label,
            String value,
            ValueChanged<String> onChange,
          ) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: TextFormField(
              initialValue: value,
              decoration: InputDecoration(labelText: label),
              onChanged: onChange,
            ),
          );
          return AlertDialog(
            title: const Text('执行设置'),
            content: SizedBox(
              width: 450,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    field('每日专注容量（分钟）', capacity, (v) => capacity = v),
                    if (!mobile)
                      field('全局快捷键（留空关闭）', key, (v) => key = v.trim()),
                    if (!mobile)
                      Text(
                        'Ctrl+Alt、Ctrl+Shift 或 Alt+Shift 加字母或数字，例如 Ctrl+Alt+T',
                        style: context.small,
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('本机离线提醒'),
                      value: enabled,
                      onChanged: (v) => refresh(() => enabled = v),
                    ),
                    Text(
                      mobile ? '请允许系统通知。省电模式可能延迟提醒，强制停止应用后需重新打开。' : '开启后关闭窗口会驻留托盘，右键托盘图标可退出。完全退出或电脑休眠时不会发送。请允许 Windows 通知。',
                      style: context.small,
                    ),
                    field('纯日期默认时间 HH:mm', clock, (v) => clock = v.trim()),
                    field('提前分钟数', advance, (v) => advance = v),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final type in Signal.values)
                          FilterChip(
                            label: Text(signalNames[type.index]),
                            selected: !disabled.contains(type.name),
                            onSelected: (v) => refresh(() {
                              if (v) {
                                disabled.remove(type.name);
                              } else {
                                disabled.add(type.name);
                              }
                            }),
                          ),
                      ],
                    ),
                    Text('任务详情、已保存日程和倒数日（长按）可单独设置。', style: context.small),
                    if (error != null)
                      Text(error!, style: TextStyle(color: context.warning)),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () async {
                  try {
                    await store.setRoutine(
                      Routine(
                        capacity: int.tryParse(capacity) ?? 0,
                        key: key,
                        enabled: enabled,
                        clock: clock,
                        advance: int.tryParse(advance) ?? -1,
                        disabled: disabled,
                        overrides: r.overrides,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (ctx.mounted) refresh(() => error = messageFor(e));
                  }
                },
                child: const Text('保存执行设置'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> sourceAlerts(String id, List<Signal> kinds) async {
    final r = board.routine, values = {...board.routine.overrides};
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('本次提醒'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('需在执行设置中启用对应提醒。', style: context.small),
                for (final type in kinds)
                  DropdownButtonFormField<int>(
                    initialValue: values['${type.name}:$id'] ?? -2,
                    decoration: InputDecoration(
                      labelText: signalNames[type.index],
                    ),
                    items: [
                      for (final n in [-2, -1, 0, 5, 15, 30, 60, 1440])
                        DropdownMenuItem(
                          value: n,
                          child: Text(
                            n == -2
                                ? '跟随默认'
                                : n == -1
                                ? '关闭'
                                : n == 0
                                ? '准时'
                                : '提前 $n 分钟',
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      final k = '${type.name}:$id';
                      if (v == -2) {
                        values.remove(k);
                      } else {
                        values[k] = v!;
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await store.setRoutine(
                  Routine.from({...r.toJson(), 'overrides': values}),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                notify(messageFor(e));
              }
            },
            child: const Text('保存提醒'),
          ),
        ],
      ),
    );
  }

  Future<void> dependencies(TaskNode node) async {
    final existing = board.requirements[node.id] ?? {};
    var query = '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) => AlertDialog(
          title: const Text('前置任务'),
          content: SizedBox(
            width: 430,
            height: 365,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: '搜索任务'),
                  onChanged: (v) => refresh(() => query = v),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final id in existing)
                        ListTile(
                          title: Text(board.path(id)),
                          subtitle: Text(
                            board.nodes[id]!.stage == Stage.done
                                ? '已完成'
                                : '等待中',
                          ),
                          trailing: IconButton(
                            tooltip: '移除前置',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => Navigator.pop(ctx, id),
                          ),
                        ),
                      const Divider(),
                      for (final n in board.nodes.values.where(
                        (n) =>
                            n.id != node.id &&
                            !existing.contains(n.id) &&
                            board.isActive(n) &&
                            n.fields.matches(query),
                      ))
                        ListTile(
                          title: Text(board.path(n.id)),
                          trailing: const Icon(Icons.add),
                          onTap: () => Navigator.pop(ctx, n.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
    if (result != null) {
      await store.require(node.id, result, !existing.contains(result));
    }
  }

  Future<void> workLog(TaskNode n) async {
    var minutes = '', date = day.today;
    String? error;
    bool busy = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) => AlertDialog(
          title: Text('记录投入 · ${n.fields.title}'),
          content: SizedBox(
            width: 390,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: date,
                    decoration: const InputDecoration(labelText: '投入日期'),
                    onChanged: (v) => date = v,
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: '实际分钟'),
                    onChanged: (v) => minutes = v,
                  ),
                  if (error != null)
                    Text(error!, style: TextStyle(color: context.warning)),
                  for (final e in board.efforts.where((e) => e.task == n.id))
                    ListTile(
                      title: Text(
                        '${minuteLabel(local(e.at))} · ${e.minutes} 分钟',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: '删除记录',
                        onPressed: () async {
                          if (await confirm(
                            ctx,
                            '删除记录',
                            '删除这次投入的 ${e.minutes} 分钟？',
                            '删除',
                          )) {
                            try {
                              await store.removeEffort(e.id);
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (err) {
                              if (ctx.mounted) {
                                refresh(() => error = messageFor(err));
                              }
                            }
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      refresh(() => busy = true);
                      try {
                        parseDay(date);
                        await store.logMinutes(
                          n.id,
                          int.tryParse(minutes) ?? 0,
                          date == day.today
                              ? widget.clock()
                              : wallTime(date, '12:00', board.settings),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          refresh(() {
                            busy = false;
                            error = messageFor(e);
                          });
                        }
                      }
                    },
              child: const Text('保存投入'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> adjustLoad(Load load) async {
    final id = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('选择任务调整安排'),
        children: [
          for (final p in load.values.entries.where((p) => p.value > 0))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p.key),
              child: Text(
                '${board.nodes[p.key]!.fields.title} · ${durationText(p.value)}',
              ),
            ),
        ],
      ),
    );
    if (!mounted || id == null) return;
    final blocks = board
        .linked(id)
        .where(
          (e) =>
              !e.allDay &&
              e.firstDay(board.settings).compareTo(day.today) <= 0 &&
              e.lastDay(board.settings).compareTo(day.today) >= 0,
        );
    if (blocks.isEmpty) {
      await perform(board.nodes[id]!, Command.plan);
      return;
    }
    final e = await showDialog<Block>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('调整时间块'),
        children: [
          for (final b in blocks)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, b),
              child: Text(b.label(board.settings)),
            ),
        ],
      ),
    );
    if (mounted && e != null) await editBlock(existing: e);
  }
}
