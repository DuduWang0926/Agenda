import 'package:material_ui/material_ui.dart';

import '../domain/inbox.dart';
import 'navigation.dart';
import '../domain/tasks.dart' show calendarDay;

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.today,
    this.autoFocus = true,
    this.hint = '添加任务',
    required this.add,
    required this.onSaved,
  });

  final Future<void> Function(TaskTitle, String?) add;
  final DateTime today;
  final bool autoFocus;
  final String hint;
  final VoidCallback onSaved;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final controller = TextEditingController();
  final focus = FocusNode();
  String? due;
  Future<void> pickDue() async {
    final date = await showDatePicker(
      context: context,
      currentDate: widget.today,
      initialDate: due == null ? widget.today : DateTime.parse(due!),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted) return;
    if (date != null) setState(() => due = calendarDay(date));
    focus.requestFocus();
  }

  bool busy = false;
  bool failed = false;

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || controller.text.trim().isEmpty) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await widget.add(TaskTitle(controller.text), due);
      if (!mounted) return;
      due = null;
      controller.clear();
      widget.onSaved();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) {
        setState(() => busy = false);
        focus.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                autofocus: widget.autoFocus,
                readOnly: busy,
                onSubmitted: (_) => submit(),
                onChanged: (_) {
                  if (failed) setState(() => failed = false);
                },
                style: TextStyle(fontSize: 15, color: context.ink),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (due != null && MediaQuery.sizeOf(context).width > 550)
                        Text(due!, style: context.small),
                      IconButton(
                        tooltip: due ?? '设置截止日期',
                        onPressed: busy ? null : pickDue,
                        icon: Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: due != null ? accent : context.muted,
                        ),
                      ),
                      if (due != null)
                        IconButton(
                          tooltip: '清除截止日期',
                          onPressed: busy
                              ? null
                              : () => setState(() => due = null),
                          icon: const Icon(Icons.close, size: 16),
                        ),
                    ],
                  ),
                  filled: true,
                  fillColor: context.panel,
                  hintStyle: TextStyle(color: context.muted, fontSize: 14),
                  prefixIcon: Icon(Icons.add, size: 24, color: accent),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: context.line),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: accent, width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                ),
              ),
            ),

            ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, child) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilledButton.icon(
                        onPressed: busy || value.text.trim().isEmpty
                            ? null
                            : submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(96, 50),
                          backgroundColor: accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        icon: Icon(
                          failed ? Icons.refresh : Icons.add,
                          size: 19,
                        ),
                        label: Text(
                          busy
                              ? '保存中'
                              : failed
                              ? '重试'
                              : '添加',
                        ),
                      ),
                    ),
            ),
          ],
        ),
        if (failed)
          Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              '保存失败，标题已保留。请检查本地存储后重试。',
              style: TextStyle(color: context.warning),
            ),
          ),
      ],
    );
  }
}
