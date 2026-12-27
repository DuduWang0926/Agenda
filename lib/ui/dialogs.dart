import 'package:material_ui/material_ui.dart';

import '../domain/tasks.dart';
import 'navigation.dart';
import 'task_views.dart';

Future<bool> confirm(
  BuildContext context,
  String title,
  String text,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> listName(BuildContext context, String? original) async {
  var value = original ?? '';
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (_, set) {
        void submit() {
          if (value.trim().isNotEmpty) Navigator.pop(ctx, value.trim());
        }

        return AlertDialog(
          title: Text(original == null ? '新建列表' : '重命名列表'),
          content: TextFormField(
            initialValue: value,
            autofocus: true,
            onChanged: (v) => set(() => value = v),
            onFieldSubmitted: (_) => submit(),
            decoration: const InputDecoration(labelText: '列表名称'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: value.trim().isEmpty ? null : submit,
              child: const Text('保存'),
            ),
          ],
        );
      },
    ),
  );
}

Future<(String, String?)?> destination(
  BuildContext context,
  Board board,
  TaskNode node,
) {
  var list = node.listId;
  String? selected = node.parentId;
  final blocked = board.subtree(node.id).map((n) => n.id).toSet();
  var query = '';
  return showDialog<(String, String?)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (_, set) {
        final choices = board
            .rows(listId: list, query: query)
            .where((r) => !blocked.contains(r.node.id))
            .toList();
        Widget option(String? id, String title) => ListTile(
          selected: id == selected,
          leading: Icon(
            id == selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 18,
          ),
          title: Text(title, style: const TextStyle(fontSize: 14)),
          onTap: () => set(() => selected = id),
        );
        return AlertDialog(
          title: const Text('移动任务及其子树'),
          content: SizedBox(
            width: 460,
            height: 410,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: list,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '目标列表'),
                  items: [
                    for (final l in board.lists.values.where(
                      (l) => !l.archived,
                    ))
                      DropdownMenuItem(
                        value: l.id,
                        child: Text(l.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => set(() {
                    list = v!;
                    selected = null;
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    hintText: '搜索目标父任务',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => set(() => query = v),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: choices.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) return option(null, '列表顶层');
                      final id = choices[i - 1].node.id;
                      return option(id, board.path(id));
                    },
                  ),
                ),
                Text('自身和后代不能作为目标。子任务将保留原有层级和内容。', style: context.small),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, (list, selected)),
              child: const Text('移动'),
            ),
          ],
        );
      },
    ),
  );
}

typedef ArchiveChoice = ({bool children, String? date, bool clear});

Future<ArchiveChoice?> archiveChoice(
  BuildContext context,
  TaskNode node,
  int childCount,
) {
  final restore = node.stage == Stage.archived;
  bool children = false;
  String? date = node.fields.planned;
  return showDialog<ArchiveChoice>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (_, set) => AlertDialog(
        title: Text(restore ? '恢复任务' : '未完成存档'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(restore ? '恢复后可继续安排任务。' : '保留任务资料，不计为完成。未勾选的子任务保持原状态。'),
              if (childCount > 0)
                CheckboxListTile(
                  value: children,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    restore ? '同时恢复当时一起存档的子任务' : '同时存档 $childCount 个未完成子任务',
                  ),
                  onChanged: (v) => set(() => children = v!),
                ),
              if (restore) ...[
                const SizedBox(height: 14),
                Text('计划日期  ${date ?? '未安排'}'),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () async {
                        final day = await showDatePicker(
                          context: ctx,
                          initialDate:
                              DateTime.tryParse(date ?? '') ?? DateTime.now(),
                          firstDate: DateTime(1),
                          lastDate: DateTime(9999, 12, 31),
                        );
                        if (day != null && ctx.mounted) {
                          set(() => date = calendarDay(day));
                        }
                      },
                      child: const Text('重新选择'),
                    ),
                    TextButton(
                      onPressed: () => set(() => date = null),
                      child: const Text('清空计划'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, (
              children: children,
              date: date,
              clear: date == null,
            )),
            child: Text(restore ? '恢复' : '存档'),
          ),
        ],
      ),
    ),
  );
}

const _labels = {
  'title': '标题',
  'listId': '所属列表',
  'parentId': '父任务',
  'position': '顺序',
  'planned': '计划日期',
  'due': '截止日期',
  'dueTime': '截止时间',
  'zone': '时区',
  'important': '重要',
  'priority': '优先级',
  'tags': '标签',
  'links': '链接',
  'notes': '备注',
  'minutes': '预计分钟',
  'completedUs': '完成时间',
  'archivedUs': '存档时间',
  'deletedUs': '删除时间',
  'deleted': '删除标记',
};

Future<void> showHistory(
  BuildContext context,
  Board board,
  List<HistoryItem> history,
  DateTime Function(DateTime) local,
) {
  String at(int us) =>
      stamp(local(DateTime.fromMicrosecondsSinceEpoch(us, isUtc: true)));
  String value(String key, dynamic v) {
    if (v == null || v == '') return '无';
    if (key.endsWith('Us')) return at(v);
    if (key == 'listId') return board.lists[v]?.name ?? v.toString();
    if (key == 'parentId') return board.nodes[v]?.fields.title ?? v.toString();
    if (v is bool) return v ? '是' : '否';
    return v.toString();
  }

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('变更历史'),
      content: SizedBox(
        width: 500,
        height: 410,
        child: ListView.separated(
          itemCount: history.length,
          separatorBuilder: (_, _) => Divider(color: context.line, height: 22),
          itemBuilder: (_, i) {
            final h = history[i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${at(h.time)}   ·   第 ${h.version} 版',
                  style: context.small,
                ),
                const SizedBox(height: 6),
                if (h.version == 1)
                  SelectableText('创建任务  ${h.after['title']}')
                else
                  for (final k in h.after.keys.where(_labels.containsKey))
                    SelectableText(
                      '${_labels[k]}    ${value(k, h.before[k])}  →  ${value(k, h.after[k])}',
                    ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('关闭'),
        ),
      ],
    ),
  );
}
