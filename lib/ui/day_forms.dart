part of 'inbox_page.dart';

class _DaySettingsForm extends StatefulWidget {
  const _DaySettingsForm({
    required this.settings,
    required this.save,
    required this.backups,
    required this.themeControl,
    required this.soundControl,
  });
  final DaySettings settings;
  final Widget backups, soundControl, themeControl;
  final Future<void> Function(DaySettings) save;
  @override
  State<_DaySettingsForm> createState() => _SettingsState();
}

class _SettingsState extends State<_DaySettingsForm> {
  late String start = widget.settings.start.toString(),
      end = widget.settings.end.toString(),
      zone = widget.settings.zone;
  late int week = widget.settings.weekStart, scale = widget.settings.scale;
  late bool due = widget.settings.showDue;
  late bool weighted = widget.settings.weighted;
  String? error;
  bool busy = false;
  Future<void> submit() async {
    setState(() => busy = true);
    try {
      await widget.save(
        DaySettings(
          start: int.tryParse(start) ?? -1,
          end: int.tryParse(end) ?? -1,
          weekStart: week,
          scale: scale,
          showDue: due,
          weighted: weighted,
          zone: zone.trim(),
        ),
      );
      if (mounted) {
        setState(() => error = null);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('日期设置已保存')));
      }
    } catch (e) {
      if (mounted) setState(() => error = messageFor(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.themeControl,
        widget.soundControl,
        Divider(height: 24, color: context.line),
        Text('临近窗口从明天算起，包含最后一天。设为 0 可关闭对应提示。', style: context.small),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: start,
          decoration: const InputDecoration(labelText: '临近开始（天）'),
          onChanged: (v) => start = v,
        ),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: end,
          decoration: const InputDecoration(labelText: '临近截止（天）'),
          onChanged: (v) => end = v,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<int>(
          initialValue: week,
          decoration: const InputDecoration(labelText: '每周起点'),
          items: [
            for (var i = 1; i <= 7; i++)
              DropdownMenuItem(value: i, child: Text('周${"一二三四五六日"[i - 1]}')),
          ],
          onChanged: (v) => week = v!,
        ),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: zone,
          decoration: const InputDecoration(
            labelText: '显示时区',
            helperText: '留空跟随本机，或输入 Asia/Shanghai、UTC 等地区名',
            helperMaxLines: 2,
          ),
          onChanged: (v) => zone = v,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<int>(
          initialValue: scale,
          decoration: const InputDecoration(labelText: '外观 · 文字比例'),
          items: [
            for (final s in [90, 100, 110, 120])
              DropdownMenuItem(value: s, child: Text('$s%')),
          ],
          onChanged: (v) => scale = v!,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('日历显示任务截止标记'),
          value: due,
          onChanged: (v) => setState(() => due = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('按预计工时计算子任务进度'),
          subtitle: const Text('只计算叶子任务，未填写估时的任务按 1 分钟计入。'),
          value: weighted,
          onChanged: (v) => setState(() => weighted = v),
        ),
        if (error != null)
          Text(error!, style: TextStyle(color: context.warning)),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: busy ? null : submit,
            child: const Text('保存设置'),
          ),
        ),
        const Divider(height: 36),
        widget.backups,
        const SizedBox(height: 32),
      ],
    ),
  );
}

class _CountdownDialog extends StatefulWidget {
  const _CountdownDialog({
    required this.day,
    required this.item,
    required this.save,
  });
  final Countdown? item;
  final DayView day;
  final Future<void> Function(Countdown) save;
  @override
  State<_CountdownDialog> createState() => _CountdownState();
}

class _CountdownState extends State<_CountdownDialog> {
  late final old = widget.item ?? const Countdown('');
  late String name = old.name, notes = old.notes;
  late String? source = old.eventId == null
      ? old.taskId
      : 'event:${old.eventId}';
  late final date = TextEditingController(text: old.target ?? widget.day.today);
  late bool annual = old.annual, pin = old.pinned;
  late int color = old.color;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    date.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      await widget.save(
        Countdown(
          name,
          id: old.id,
          version: old.version,
          target: source == null ? date.text.trim() : null,
          taskId: source?.startsWith('event:') == true ? null : source,
          eventId: source?.startsWith('event:') == true
              ? source!.substring(6)
              : null,
          notes: notes,
          pinned: pin,
          annual: annual,
          archived: old.archived,
          color: color,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = messageFor(e);
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = widget.day.board;
    final options = board.nodes.values.where(
      (n) =>
          n.id == old.taskId ||
          (n.stage != Stage.trash && n.fields.due != null),
    );
    return AlertDialog(
      title: Text(widget.item == null ? '新建倒数日' : '编辑倒数日'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: '名称'),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: source ?? '',
                decoration: const InputDecoration(labelText: '日期来源'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('独立日期')),
                  if (old.eventId != null &&
                      !board.blocks.containsKey(old.eventId))
                    DropdownMenuItem(
                      value: 'event:${old.eventId}',
                      child: const Text('已删除日程'),
                    ),
                  for (final e in board.blocks.values)
                    DropdownMenuItem(
                      value: 'event:${e.id}',
                      child: Text(
                        '日程 · ${e.firstDay(board.settings)} · ${e.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  for (final n in options)
                    DropdownMenuItem(
                      value: n.id,
                      child: Text(
                        '${widget.day.dueDay(n.fields) ?? "无截止"} · ${board.path(n.id)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => source = v == '' ? null : v),
              ),
              const SizedBox(height: 16),
              if (source == null)
                TextField(
                  controller: date,
                  decoration: InputDecoration(
                    labelText: '目标日期',
                    hintText: 'YYYY-MM-DD',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final parsed = DateTime.tryParse(date.text);
                        final chosen = await showDatePicker(
                          context: context,
                          initialDate:
                              parsed != null &&
                                  parsed.year >= 1 &&
                                  parsed.year <= 9999
                              ? parsed
                              : widget.day.date,
                          currentDate: widget.day.date,
                          firstDate: DateTime(1),
                          lastDate: DateTime(9999, 12, 31),
                        );
                        if (mounted && chosen != null) {
                          date.text = calendarDay(chosen);
                        }
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: '备注'),
                onChanged: (v) => notes = v,
              ),
              CheckboxListTile(
                title: const Text('置顶'),
                value: pin,
                onChanged: (v) => setState(() => pin = v!),
              ),
              CheckboxListTile(
                title: const Text('每年重复，过期转至下次周年'),
                value: annual,
                onChanged: (v) => setState(() => annual = v!),
              ),
              Wrap(
                children: [
                  for (final c in [
                    0xff096d62,
                    0xff3156be,
                    0xff8247ac,
                    0xffc03055,
                    0xffab4b16,
                  ])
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
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: busy ? null : submit, child: const Text('保存')),
      ],
    );
  }
}
