part of 'tasks.dart';

/// A saved view stores criteria, never a copy of the matching tasks.
class TaskFilter {
  const TaskFilter(
    this.name, {
    this.id,
    this.listId,
    this.query = '',
    this.horizon,
    this.finished = false,
    this.starred = false,
    this.priority,
  });
  final String name, query;
  final String? id, listId;
  final int? horizon, priority;
  final bool finished, starred;
  void validate() {
    if (name.trim().isEmpty) throw const FormatException('请输入筛选名称');
    if (horizon != null && (horizon! < 1 || horizon! > 3650)) {
      throw const FormatException('截止范围请输入 1 至 3650 天');
    }
    if (priority != null && (priority! < 0 || priority! > 3)) {
      throw const FormatException('优先级无效');
    }
  }

  Set<String> matches(DayView day) {
    final result = <String>{};
    for (final n in day.board.nodes.values) {
      if (listId != null && n.listId != listId) continue;
      if (day.board.hidden.contains(n.id) ||
          (finished ? n.stage != Stage.done : !day.board.isActive(n))) {
        continue;
      }
      final f = n.fields;
      if (!f.matches(query) ||
          starred && !f.important ||
          priority != null && f.priority != priority) {
        continue;
      }
      if (horizon != null) {
        final due = day.dueDay(f);
        if (due == null) continue;
        final distance = day.distance(due);
        if (distance < 1 || distance > horizon!) continue;
      }
      result.add(n.id);
    }
    return result;
  }
}

typedef AttachmentInfo = ({String id, String taskId, String name, int size});
const attachmentLimit = 8 * 1024 * 1024;

String attachmentName(String input) {
  final name = input.trim();
  if (name.isEmpty ||
      name == '.' ||
      name == '..' ||
      RegExp(r'[\\/:*?"<>|\x00-\x1f]').hasMatch(name)) {
    throw const FormatException('附件名称无效，请重命名后再试');
  }
  return name;
}
