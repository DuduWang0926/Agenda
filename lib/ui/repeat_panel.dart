part of 'inbox_page.dart';

const frequencies = {
  'DAILY': '日',
  'WEEKLY': '周',
  'MONTHLY': '月',
  'YEARLY': '年',
  'AFTER': '完成后',
};
Future<Scope?> chooseScope(BuildContext context) => showDialog<Scope>(
  context: context,
  builder: (ctx) => SimpleDialog(
    title: const Text('应用范围'),
    children: [
      for (final scope in Scope.values)
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, scope),
          child: Text(['本次', '本次及以后', '整个系列'][scope.index]),
        ),
    ],
  ),
);

extension _RepeatPanel on _WorkspaceState {
  Future<void> extendRange(DateTime date) async {
    if (board.series.isEmpty) return;
    try {
      await store.expand(calendarDay(date.add(const Duration(days: 40))));
    } catch (e) {
      notify(messageFor(e));
    }
  }

  Future<void> repeatPanel(String id, String? start, {Series? revision}) async {
    final s = board.membership[id];
    if (s != null && revision == null) {
      await manageSeries(s, id);
      return;
    }
    if (start == null) {
      notify('请先为任务设置计划日期');
      return;
    }
    final previous = revision?.rule;
    var freq = previous?.freq ?? 'DAILY',
        step = previous?.interval.toString() ?? '1',
        count = previous?.count?.toString() ?? '',
        until = previous?.until ?? '',
        semester = previous?.semester ?? '',
        parity = previous?.parity ?? 0;
    final days = previous != null && previous.weekdays.isNotEmpty
        ? previous.weekdays.toSet()
        : {civilDate(start).weekday};
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) {
          Widget input(
            String label,
            ValueChanged<String> change, {
            String value = '',
          }) => TextFormField(
            key: ValueKey(label),
            initialValue: value,
            decoration: InputDecoration(labelText: label),
            onChanged: change,
          );
          return AlertDialog(
            title: const Text('设置重复'),
            content: SizedBox(
              width: 410,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('首期 $start · 沿用本次时间及截止偏移', style: context.small),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final f in frequencies.entries)
                          if (revision == null
                              ? f.key != 'AFTER' || board.nodes.containsKey(id)
                              : (f.key == 'AFTER') ==
                                    revision.rule.afterCompletion)
                            ChoiceChip(
                              label: Text(
                                f.key == 'AFTER' ? '完成后间隔' : '每${f.value}',
                              ),
                              selected: freq == f.key,
                              onSelected: (_) => refresh(() {
                                freq = f.key;
                                parity = 0;
                              }),
                            ),
                      ],
                    ),
                    if (parity == 0)
                      input(
                        freq == 'AFTER'
                            ? '完成后间隔（天）'
                            : '间隔（${frequencies[freq]}）',
                        (v) => step = v,
                        value: step,
                      ),
                    if (freq == 'WEEKLY') ...[
                      Wrap(
                        children: [
                          for (var i = 1; i <= 7; i++)
                            FilterChip(
                              label: Text('一二三四五六日'[i - 1]),
                              selected: days.contains(i),
                              onSelected: (v) => refresh(() {
                                if (v) {
                                  days.add(i);
                                } else {
                                  days.remove(i);
                                }
                              }),
                            ),
                        ],
                      ),
                      Wrap(
                        children: [
                          for (var i = 0; i < 3; i++)
                            ChoiceChip(
                              label: Text(['按间隔', '单周', '双周'][i]),
                              selected: i == parity,
                              onSelected: (_) => refresh(() => parity = i),
                            ),
                        ],
                      ),
                      if (parity != 0)
                        input(
                          '学期第一周周一 YYYY-MM-DD',
                          (v) => semester = v,
                          value: semester,
                        ),
                    ],
                    input('总次数（含首期）', (v) => count = v, value: count),
                    input('结束日期 YYYY-MM-DD', (v) => until = v, value: until),
                    Text('结束条件选填一项，留空持续重复。', style: context.small),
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
                    if (count.isNotEmpty && until.isNotEmpty) {
                      throw const FormatException('请只选一种结束条件');
                    }
                    final rule = Rule(
                      start,
                      freq: freq,
                      interval: parity == 0 ? int.tryParse(step) ?? 0 : 1,
                      weekdays: freq == 'WEEKLY' ? days.toList() : [],
                      parity: parity,
                      semester: parity == 0 ? null : semester.trim(),
                      count: count.isEmpty ? null : int.tryParse(count) ?? 0,
                      until: until.isEmpty ? null : until.trim(),
                    );
                    if (revision == null) {
                      await store.repeat(id, rule);
                    } else {
                      await store.reviseRule(revision.id, rule);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (ctx.mounted) refresh(() => error = messageFor(e));
                  }
                },
                child: Text(revision == null ? '开始重复' : '保存整个系列规则'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> manageSeries(Series s, [String? id]) async {
    final r = s.rule;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          r.afterCompletion
              ? '完成后 ${r.interval} 天生成下一期'
              : '${r.start} 起 · 每 ${r.parity == 0 ? r.interval : 2} ${frequencies[r.freq]}',
        ),
        children: [
          for (final op in [
            if (id != null && s.stop == null && !r.afterCompletion) '跳过本次',
            if (s.stop == null) '修改整个系列规则',
            if (s.paused) '恢复' else if (s.stop == null) '暂停',
            if (s.stop == null || s.paused) '结束',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, op),
              child: Text(op),
            ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              r.afterCompletion
                  ? '保留当前期次，暂停期间不生成下一期。'
                  : '暂停或结束从明天起生效，保留历史。恢复时会补齐暂停期间的期次。',
              style: context.small,
            ),
          ),
        ],
      ),
    );
    if (action == null || !mounted) return;
    try {
      if (action == '修改整个系列规则') {
        await repeatPanel(s.id, r.start, revision: s);
        return;
      }
      if (action == '结束' &&
          !await confirm(context, '结束系列', '结束后不能恢复，今天及以前的记录保留。', '结束')) {
        return;
      }
      await store.control(s.id, action, member: id);
    } catch (e) {
      notify(messageFor(e));
    }
  }

  Future<void> refreshSubscription(Series s, {bool automatic = false}) async {
    if (localTest) {
      if (!automatic) notify('离线测试中，已暂停订阅');
      return;
    }
    if (!refreshing.add(s.id)) return;
    try {
      await refreshFeed(store, s, board.settings.zone);
      if (!automatic) notify('课表已刷新');
    } catch (e) {
      if (!automatic) notify('刷新失败，保留上次课表 · $e');
    } finally {
      refreshing.remove(s.id);
    }
  }

  Future<void> exchange() async {
    const types = [
      XTypeGroup(label: 'iCalendar', extensions: ['ics']),
    ];
    var calendar = board.calendars.first.id!,
        url = '',
        source = '',
        update = false;
    IcsPreview? preview;
    String? error;
    bool busy = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, refresh) {
          Future<void> run(Future<void> Function() action) async {
            if (busy) return;
            refresh(() {
              busy = true;
              error = null;
            });
            try {
              await action();
            } catch (e) {
              error = e.toString();
            } finally {
              if (ctx.mounted) refresh(() => busy = false);
            }
          }

          final p = preview;
          return AlertDialog(
            insetPadding: mobile
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 24)
                : null,
            title: const Text('ICS 与重复系列'),
            content: SizedBox(
              width: 530,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: calendar,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: '目标 / 导出日历'),
                      items: [
                        for (final c in board.calendars)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) => calendar = v!,
                    ),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => run(() async {
                            final String data;
                            if (mobile) {
                              final doc = await openDocument();
                              if (doc == null) return;
                              data = doc.data;
                              source = doc.source;
                            } else {
                              final f = await openFile(
                                acceptedTypeGroups: types,
                              );
                              if (f == null) return;
                              data = await f.readAsString();
                              source = f.path;
                            }
                            preview = null;
                            preview = IcsPreview(
                              data,
                              zone: board.settings.zone,
                            );
                          }),
                          child: const Text('打开 ICS 预览'),
                        ),
                        TextButton(
                          onPressed: () => run(() async {
                            if (mobile) {
                              final saved = await saveDocument(
                                'Agenda.ics',
                                exportIcs(board, calendar),
                              );
                              if (saved != null) notify('已导出 $saved');
                              return;
                            }
                            final path = await getSaveLocation(
                              suggestedName: 'Agenda.ics',
                              acceptedTypeGroups: types,
                            );
                            if (path == null) return;
                            final file = File(
                              path.path.toLowerCase().endsWith('.ics')
                                  ? path.path
                                  : '${path.path}.ics',
                            );
                            await file.create(exclusive: true);
                            await file.writeAsString(
                              exportIcs(board, calendar),
                              flush: true,
                            );
                            notify('已导出 ${file.path}');
                          }),
                          child: const Text('导出 ICS'),
                        ),
                      ],
                    ),
                    if (p != null) ...[
                      Text('${p.items.length} 项可导入 · ${p.errors.length} 项失败'),
                      for (final e in p.errors)
                        Text(e, style: TextStyle(color: context.warning)),
                      for (final s in p.items)
                        Builder(
                          builder: (_) {
                            final e = s.event(s.rule.start);
                            return Text(
                              '${e.title} · ${e.start} – ${e.end} · ${e.allDay ? "全天" : e.zone} · ${s.rule.count == 1 ? "单次" : "每 ${s.rule.interval} ${frequencies[s.rule.freq]}"} · ${s.rule.weekdays.map((i) => '周${'一二三四五六日'[i - 1]}').join(' ')} ${s.rule.count == null ? s.rule.until ?? '' : '${s.rule.count} 次'} · ${s.exceptions.length} 个例外${s.exceptions.entries.map((p) => '\n${p.key} → ${p.value == null ? '停课' : decodeBlock(p.value).start}').join()}',
                            );
                          },
                        ),
                      CheckboxListTile(
                        title: const Text('更新同来源重复项（默认跳过）'),
                        value: update,
                        onChanged: (v) => refresh(() => update = v!),
                      ),
                      FilledButton(
                        onPressed: p.items.isEmpty
                            ? null
                            : () => run(() async {
                                await store.importSeries(
                                  p.items,
                                  source,
                                  calendar,
                                  update: update,
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                                notify('已处理 ${p.items.length} 项');
                              }),
                        child: const Text('确认导入'),
                      ),
                    ],
                    const Divider(),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: '只读订阅地址 · 每 30 分钟检查',
                      ),
                      onChanged: (v) => url = v.trim(),
                    ),
                    TextButton(
                      onPressed: () => run(() async {
                        final id = await store.subscribe(url, calendar);
                        final b = await store.watchBoard().first;
                        if (ctx.mounted) Navigator.pop(ctx);
                        await refreshSubscription(
                          b.series.singleWhere((s) => s.id == id),
                        );
                      }),
                      child: const Text('添加并刷新'),
                    ),
                    for (final s in board.series.where((s) => s.subscription))
                      ListTile(
                        title: Text(s.source),
                        subtitle: Text(
                          '最近成功 · ${s.success == null ? "尚未刷新" : minuteLabel(DateTime.parse(s.success!).toLocal())}',
                        ),
                        trailing: IconButton(
                          tooltip: '手动刷新',
                          icon: const Icon(Icons.refresh),
                          onPressed: () {
                            Navigator.pop(ctx);
                            refreshSubscription(s);
                          },
                        ),
                      ),
                    const Divider(),
                    Text('本地系列', style: context.small),
                    for (final s in board.series.where(
                      (s) => !s.feed && s.rule.count != 1,
                    ))
                      ListTile(
                        title: Text(s.seeds.values.first['title']),
                        subtitle: Text(
                          '${s.rule.start} · ${s.paused
                              ? "已暂停"
                              : s.stop == null
                              ? "重复中"
                              : "已结束"}',
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          manageSeries(s);
                        },
                      ),
                    if (busy) const LinearProgressIndicator(),
                    if (error != null)
                      Text(error!, style: TextStyle(color: context.warning)),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('关闭'),
              ),
            ],
          );
        },
      ),
    );
  }
}
