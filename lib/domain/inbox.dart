typedef Clock = DateTime Function();
typedef IdGenerator = String Function();
typedef LocalTime = DateTime Function(DateTime utc);

final class TaskTitle {
  TaskTitle(String input) : value = input.trim() {
    if (value.isEmpty) throw const FormatException('请输入任务标题');
  }

  final String value;
}

final class InboxTask {
  const InboxTask({
    required this.id,
    required this.listId,
    required this.title,
    required this.createdAt,
  });

  final String id;
  final String listId;
  final String title;
  final DateTime createdAt;
}

abstract interface class Inbox {
  Stream<List<InboxTask>> watchTasks();
  Future<void> add(TaskTitle title);
}
