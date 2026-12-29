part of 'inbox_page.dart';

extension _Dashboard on _WorkspaceState {
  Widget periodBar() {
    final weekly = filter == Filter.week;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: '上一周期',
          onPressed: () => shift(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          weekly
              ? '${calendarDay(day.week)} — ${calendarDay(day.week.add(const Duration(days: 6)))}'
              : '${day.month.year} 年 ${day.month.month} 月',
        ),
        IconButton(
          tooltip: '下一周期',
          onPressed: () => shift(1),
          icon: const Icon(Icons.chevron_right),
        ),
        TextButton(
          onPressed: () => shift(0),
          child: Text(weekly ? '本周' : '本月'),
        ),
      ],
    );
  }

  Widget dashboard() {
    if (section == Section.review) {
      return _ReviewPanel(workspace: this, source: board, today: day.today);
    }
    if (section == Section.calendar) return _Planner(workspace: this);
    if (section == Section.settings) {
      return _DaySettingsForm(
        settings: board.settings,
        save: store.configure,
        themeControl: Column(children: [appearanceSettings(), themeSettings()]),
        soundControl: mobile ? const SizedBox.shrink() : Column(
          children: [
            packSettings(),
            if (pack != null) iconSettings(),
            if (pack != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  completionSound
                      ? Icons.volume_up_outlined
                      : Icons.volume_off_outlined,
                  color: pageAccent,
                ),
                title: const Text('任务完成提示音'),
                subtitle: Text(
                  '使用 Microsoft To Do 完成音效，仅在本机生效',
                  style: context.small,
                ),
                value: completionSound,
                onChanged: (enabled) async {
                  if (enabled &&
                      !await confirm(
                        context,
                        '开启任务完成提示音？',
                        '勾选任务并成功保存后，播放一次 Microsoft To Do 的完成提示音。',
                        '确认开启',
                      )) {
                    return;
                  }
                  if (!mounted) return;
                  completionSound = enabled;
                  repaint();
                  savePreferences();
                },
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.volume_off_outlined),
                title: Text('任务完成提示音'),
                trailing: Text('DLC', style: context.small),
              ),
          ],
        ),
        backups: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (lan case final sync?) ...[
              SyncPanel(sync),
              const Divider(height: 36),
            ],
            backupPanel(),
            const Divider(height: 36),
            routineSettings(),
          ],
        ),
      );
    }
    final home = section == Section.home;
    final active = day.events();
    final archived = day.events(archived: true);
    final widgets = <Widget>[];
    void heading(
      String title,
      int count, {
      bool danger = false,
      Widget? action,
    }) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$title  ·  $count',
                  style: TextStyle(
                    color: hasBackground
                        ? Colors.white
                        : danger
                        ? context.warning
                        : context.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      );
    }

    void group(Filter key, String label, {bool? timed}) {
      final nodes = day
          .ids(key)
          .map((id) => board.nodes[id]!)
          .where((n) => timed == null || (n.fields.dueTime != null) == timed)
          .toList();
      final plan = key == Filter.today || key == Filter.start;
      String sortKey(TaskNode n) => plan
          ? n.fields.planned!
          : day.dueDay(n.fields)! +
                (n.fields.deadline == null
                    ? '99:99'
                    : stamp(local(n.fields.deadline!)).substring(12));
      nodes.sort((a, b) => sortKey(a).compareTo(sortKey(b)));
      heading(
        label,
        nodes.length,
        danger: key == Filter.overdue && nodes.isNotEmpty,
      );
      final grouped = <String>{};
      for (final n in nodes) {
        final series = board.membership[n.id];
        if (key == Filter.today && series != null) {
          final group = nodes.where((v) => board.membership[v.id] == series);
          if (group.length > 1) {
            final expanded = openSeries.contains(series.id);
            if (grouped.add(series.id)) {
              final today = group
                  .where((v) => v.fields.planned == day.today)
                  .length;
              widgets.add(
                ListTile(
                  tileColor: context.panel,
                  leading: Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  title: Text(
                    '${n.fields.title} · 今日 $today 次，往期 ${group.length - today} 次',
                  ),
                  onTap: () => toggleSeries(series.id),
                ),
              );
            }
            if (!expanded) continue;
          }
        }

        final f = n.fields;
        final hint = switch (key) {
          Filter.today =>
            f.planned == day.today ? '今日计划' : '结转 · 原计划 ${f.planned}',
          Filter.start => '${day.distance(f.planned!)} 天后开始',
          Filter.end => '${day.distance(day.dueDay(f)!)} 天后截止',
          _ => f.deadline == null ? day.dueDay(f)! : stamp(local(f.deadline!)),
        };
        widgets.add(
          TaskRow(
            row: (node: n, depth: 0, expandable: false),
            board: board,
            selected: false,
            collapsed: false,
            activate: () => perform(n, Command.expand),
            toggle: () {},
            perform: perform,
            showList: true,
            hint: hint,
          ),
        );
      }
    }

    if (home) {
      final load = day.load;
      widgets.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.dark
                ? const Color(0xf2272e37)
                : const Color(0xe6ffffff),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 6,
            children: [
              Text(
                '待处理 ${day.visibleCount} 项',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pageAccent,
                ),
              ),
              Text(
                '今日已完成 ${day.completed} 项',
                style: TextStyle(color: pageAccent),
              ),
              Text(
                '预计专注 ${durationText(load.minutes)} / 容量 ${durationText(load.capacity)}',
                style: TextStyle(
                  color: context.ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (load.missing.isNotEmpty)
                Text('缺估时 ${load.missing.length} 项', style: context.small),
              if (load.over > 0)
                TextButton(
                  onPressed: () => adjustLoad(load),
                  child: Text(
                    '超出 ${durationText(load.over)} · 重新安排',
                    style: TextStyle(color: context.warning),
                  ),
                ),
              Text(
                board.settings.zone.isEmpty ? '本机时区' : board.settings.zone,
                style: context.small,
              ),
            ],
          ),
        ),
      );
      group(Filter.today, '今日任务');
      group(Filter.overdue, '逾期');
      group(Filter.due, '今日截止 · 指定时刻', timed: true);
      group(Filter.due, '今日截止 · 仅日期', timed: false);
      group(Filter.start, '临近开始');
      group(Filter.end, '临近截止');
    }
    heading(
      home ? '大事倒数日' : '进行中',
      active.length,
      action: home
          ? null
          : TextButton.icon(
              style: hasBackground
                  ? TextButton.styleFrom(foregroundColor: Colors.white)
                  : null,
              onPressed: () => editEvent(null),
              icon: const Icon(Icons.add),
              label: const Text('新建倒数日'),
            ),
    );
    if (active.isEmpty) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text('添加考试、出行或纪念日，提前多久都能在首页看到。', style: backgroundLabel),
        ),
      );
    }
    widgets.addAll(active.map(eventTile));
    if (!home) {
      heading('已归档', archived.length);
      widgets.addAll(archived.map(eventTile));
    }
    widgets.add(const SizedBox(height: 40));
    if (home) {
      final planner = _glass(
        context,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: _Planner(workspace: this, home: true),
        ),
        calendar: true,
      );
      return LayoutBuilder(
        builder: (_, size) {
          if (mobile || size.maxWidth < 700) {
            return ListView(
              children: [
                widgets.first,
                if (showPlanner) SizedBox(height: 265, child: planner),
                ...widgets.skip(1),
              ],
            );
          }
          return Column(
            children: [
              SizedBox(width: double.infinity, child: widgets.first),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: ListView(
                        primary: false,
                        children: widgets.skip(1).toList(),
                      ),
                    ),
                    if (showPlanner) ...[
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: planner,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      );
    }
    return ListView(key: ValueKey(section), children: widgets);
  }

  Future<void> editEvent(Countdown? item) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _CountdownDialog(item: item, day: day, save: store.saveCountdown),
  );

  Widget eventTile(Countdown item) {
    final target = day.target(item);
    final diff = target == null ? null : day.distance(target);
    final label = diff == null
        ? '来源日期不可用或已删除'
        : diff == 0
        ? '今天'
        : diff < 0
        ? '已过 ${-diff} 天'
        : '还有 $diff 天';
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: context.dark ? const Color(0xfa272e37) : const Color(0xf2ffffff),
        elevation: .6,
        shadowColor: const Color(0x55202020),
        clipBehavior: Clip.antiAlias,
        borderRadius: taskCorners,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: Icon(
            item.pinned ? Icons.push_pin : Icons.event,
            color: context.readable(Color(item.color)),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              color: context.readable(Color(item.color)),
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            [
              label,
              ?target,
              if (item.annual) '每年',
              if (item.eventId != null)
                board.blocks[item.eventId]?.title ?? '日程已删除',
              if (item.taskId != null)
                board.nodes[item.taskId]?.fields.title ?? '来源不可用',
              if (item.notes.isNotEmpty) item.notes,
            ].join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => editEvent(item),
          onLongPress: () => sourceAlerts(item.id!, [Signal.countdown]),
          trailing: IconButton(
            tooltip: item.archived ? '恢复倒数日' : '归档倒数日',
            icon: Icon(
              item.archived ? Icons.unarchive_outlined : Icons.archive_outlined,
            ),
            onPressed: () async {
              try {
                await store.saveCountdown(item.archive(!item.archived));
              } catch (e) {
                notify(messageFor(e));
              }
            },
          ),
        ),
      ),
    );
  }
}
