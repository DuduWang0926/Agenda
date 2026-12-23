import 'package:material_ui/material_ui.dart';

import '../domain/inbox.dart';
import 'navigation.dart';

class Composer extends StatefulWidget {
  const Composer({super.key, required this.add, required this.onSaved});

  final Future<void> Function(TaskTitle) add;
  final VoidCallback onSaved;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final controller = TextEditingController();
  final focus = FocusNode();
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
      await widget.add(TaskTitle(controller.text));
      if (!mounted) return;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                autofocus: true,
                readOnly: busy,
                onSubmitted: (_) => submit(),
                onChanged: (_) {
                  if (failed) setState(() => failed = false);
                },
                style: const TextStyle(fontSize: 15, color: ink),
                decoration: InputDecoration(
                  hintText: '输入任务标题，按 Enter 添加',
                  hintStyle: const TextStyle(color: muted, fontSize: 14),
                  prefixIcon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: muted,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: accent, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, child) => FilledButton.icon(
                onPressed: busy || value.text.trim().isEmpty ? null : submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(96, 50),
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(failed ? Icons.refresh : Icons.add, size: 19),
                label: Text(
                  busy
                      ? '保存中'
                      : failed
                      ? '重试'
                      : '添加',
                ),
              ),
            ),
          ],
        ),
        if (failed)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              '保存失败，标题已保留。请检查本地存储后重试。',
              style: TextStyle(color: Color(0xffad3a2e)),
            ),
          ),
      ],
    );
  }
}
