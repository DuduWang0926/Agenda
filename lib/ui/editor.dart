import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/tasks.dart';
import 'navigation.dart';

String messageFor(Object e) => switch (e) {
  FormatException() => e.message,
  StateError() => e.message,
  _ => '本地存储操作失败，请检查磁盘空间和权限后重试。',
};

class TaskEditor extends StatefulWidget {
  const TaskEditor({
    super.key,
    required this.fields,
    required this.save,
    required this.heading,
    required this.today,
    this.displayZone = '',
    this.parent,
    this.children = const [],
  });
  final TaskFields fields;
  final TaskFields? parent;
  final Iterable<TaskNode> children;
  final String heading, displayZone;
  final DateTime Function() today;
  final Future<void> Function(TaskFields) save;
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late final f = widget.fields;
  late final title = TextEditingController(text: f.title);
  late final planned = TextEditingController(text: f.planned);
  late final due = TextEditingController(text: f.due);
  late final clock = TextEditingController(text: f.dueTime);
  late final zone = TextEditingController(text: f.zone);
  late final tags = TextEditingController(text: f.tags);
  late final notes = TextEditingController(text: f.notes);
  late final links = TextEditingController(text: f.links);
  late final minutes = TextEditingController(text: f.minutes?.toString());
  late int priority = f.priority;
  late bool important = f.important;
  bool saving = false;
  String? error;
  final zoneFocus = FocusNode();
  @override
  void dispose() {
    for (final c in [
      title,
      planned,
      due,
      clock,
      zone,
      tags,
      notes,
      links,
      minutes,
    ]) {
      c.dispose();
    }
    zoneFocus.dispose();
    super.dispose();
  }

  TaskFields values() {
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final time = text(clock);
    final date = text(due);
    final result = TaskFields(
      title.text.trim(),
      planned: text(planned),
      due: date,
      dueTime: time,
      zone: time == null
          ? null
          : text(zone) ??
                (widget.displayZone.isEmpty
                    ? deviceZone(date, time)
                    : widget.displayZone),
      priority: priority,
      important: important,
      tags: tags.text.trim(),
      notes: notes.text,
      links: links.text.trim(),
      minutes: text(minutes) == null
          ? null
          : int.tryParse(minutes.text.trim()) ?? -1,
    );
    result.validate();
    return result;
  }

  List<String> warnings() {
    try {
      final v = values();
      return [
        ...v.conflicts(widget.parent),
        for (final n in widget.children)
          if (n.fields.conflicts(v).contains('子任务晚于父任务截止日期'))
            '「${n.fields.title}」晚于当前截止日期',
      ];
    } on FormatException {
      return [];
    }
  }

  Future<void> submit() async {
    if (saving) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.save(values());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = messageFor(e);
        });
      }
    }
  }

  Widget field(
    TextEditingController c,
    String label, {
    String? hint,
    int lines = 1,
    Widget? suffix,
    bool live = false,
  }) {
    return TextField(
      controller: c,
      minLines: lines,
      maxLines: lines == 1 ? 1 : 10,
      autofocus: c == title,
      onChanged: live ? (_) => setState(() {}) : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffix,
      ),
    );
  }

  Widget date(TextEditingController c, String label) {
    return field(
      c,
      label,
      hint: 'YYYY-MM-DD',
      live: true,
      suffix: IconButton(
        tooltip: '选择$label',
        icon: const Icon(Icons.calendar_today_outlined, size: 17),
        onPressed: () async {
          final selected = await showDatePicker(
            context: context,
            currentDate: widget.today(),
            initialDate: switch (DateTime.tryParse(c.text)) {
              final DateTime d when d.year >= 1 && d.year <= 9999 => d,
              _ => widget.today(),
            },
            firstDate: DateTime(1),
            lastDate: DateTime(9999, 12, 31),
          );
          if (selected != null && mounted) {
            setState(() => c.text = calendarDay(selected));
          }
        },
      ),
    );
  }

  Widget pair(Widget a, Widget b) => LayoutBuilder(
    builder: (_, size) => size.maxWidth < 400
        ? Column(children: [a, const SizedBox(height: 16), b])
        : Row(
            children: [
              Expanded(child: a),
              const SizedBox(width: 14),
              Expanded(child: b),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 18);
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 570, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.heading,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: context.ink,
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(1, 10, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field(title, '标题', live: true),
                      gap,
                      pair(date(planned, '计划日期'), date(due, '截止日期')),
                      Wrap(
                        spacing: 6,
                        children: [
                          TextButton(
                            onPressed: () => setState(
                              () => planned.text = calendarDay(widget.today()),
                            ),
                            child: const Text('加入今天'),
                          ),
                          TextButton(
                            onPressed: () => setState(planned.clear),
                            child: const Text('清空计划'),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              due.clear();
                              clock.clear();
                              zone.clear();
                            }),
                            child: const Text('清空截止'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      pair(
                        field(
                          clock,
                          '截止时间',
                          hint: 'HH:mm，留空即全天',
                          live: true,
                          suffix: IconButton(
                            icon: const Icon(Icons.schedule, size: 18),
                            tooltip: '选择截止时间',
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.fromDateTime(
                                  widget.today(),
                                ),
                              );
                              if (t != null && mounted) {
                                setState(
                                  () => clock.text =
                                      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}",
                                );
                              }
                            },
                          ),
                        ),
                        Autocomplete<String>(
                          textEditingController: zone,
                          focusNode: zoneFocus,
                          optionsBuilder: (v) =>
                              ['UTC', ...tz.timeZoneDatabase.locations.keys]
                                  .where(
                                    (s) => s.toLowerCase().contains(
                                      v.text.toLowerCase(),
                                    ),
                                  )
                                  .take(50),
                          onSelected: (_) => setState(() {}),
                          fieldViewBuilder: (_, c, focus, submit) => TextField(
                            controller: c,
                            focusNode: focus,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => submit(),
                            decoration: InputDecoration(
                              labelText: '时区',
                              hintText: widget.displayZone.isEmpty
                                  ? '默认采用本机偏移'
                                  : widget.displayZone,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '仅有截止时间时使用时区。可输入 Asia/Shanghai 等地区名。',
                        style: context.small,
                      ),
                      for (final text in warnings())
                        Text(
                          '⚠ $text，仍可保存',
                          style: TextStyle(color: context.warning),
                        ),
                      gap,
                      pair(
                        DropdownButtonFormField<int>(
                          initialValue: priority,
                          decoration: const InputDecoration(labelText: '优先级'),
                          items: [
                            for (var i = 0; i < priorityNames.length; i++)
                              DropdownMenuItem(
                                value: i,
                                child: Text(priorityNames[i]),
                              ),
                          ],
                          onChanged: (i) => setState(() => priority = i!),
                        ),
                        field(minutes, '预计分钟', hint: '例如 45'),
                      ),
                      CheckboxListTile(
                        value: important,
                        onChanged: (v) => setState(() => important = v!),
                        contentPadding: EdgeInsets.zero,
                        title: const Text('标记为重要'),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      field(tags, '标签', hint: '用逗号分隔'),
                      gap,
                      field(notes, 'Markdown 备注', lines: 3),
                      gap,
                      field(links, '网页链接', hint: '每行一个 https://…', lines: 2),
                    ],
                  ),
                ),
              ),
              if (error != null)
                Text(error!, style: TextStyle(color: context.warning)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: saving ? null : () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: saving ? null : submit,
                    child: Text(saving ? '保存中' : '保存'),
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
