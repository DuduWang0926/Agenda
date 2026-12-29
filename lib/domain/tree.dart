part of 'tasks.dart';

typedef TreeRow = ({TaskNode node, int depth, bool expandable});

class Board {
  Board(
    Iterable<Project> projects,
    Iterable<TaskNode> tasks, {
    this.settings = const DaySettings(),
    this.countdowns = const [],
    this.calendars = const [PlannerCalendar.personal],
    this.blocks = const {},
    this.series = const [],
    this.routine = const Routine(),
    this.requirements = const {},
    this.efforts = const [],
    this.marks = const {},
    this.filters = const [],
    this.attachments = const [],
  }) : lists = {for (final list in projects) list.id: list},
       nodes = {for (final task in tasks) task.id: task} {
    for (final node in nodes.values) {
      (children[node.parentId] ??= []).add(node);
    }
  }
  final Routine routine;
  final List<TaskFilter> filters;
  final List<AttachmentInfo> attachments;
  final Map<String, Set<String>> requirements;
  final List<Effort> efforts;
  final Map<String, Mark> marks;
  final List<Series> series;
  late final membership = {
    for (final s in series)
      for (final id in s.members.values) id: s,
  };
  late final hidden = {
    for (final s in series)
      for (final e in s.members.entries)
        if (s.hidden(e.key)) e.value,
  };
  final DaySettings settings;
  final List<PlannerCalendar> calendars;
  final Map<String, Block> blocks;
  final List<Countdown> countdowns;
  final Map<String, Project> lists;
  final Map<String, TaskNode> nodes;
  final children = <String?, List<TaskNode>>{};
  final _progress = <String, (int, int)>{};
  Project get inbox => lists.values.singleWhere((l) => l.inbox);

  bool isActive(TaskNode n) =>
      !hidden.contains(n.id) &&
      n.stage == Stage.active &&
      !lists[n.listId]!.archived;

  List<TaskNode> ancestors(String id) {
    final result = <TaskNode>[];
    final seen = {id};
    var parent = nodes[id]!.parentId;
    while (parent != null) {
      if (!seen.add(parent)) throw StateError('任务路径存在循环');
      final node = nodes[parent]!;
      result.add(node);
      parent = node.parentId;
    }
    return result.reversed.toList();
  }

  String path(String id) => [
    lists[nodes[id]!.listId]!.name,
    for (final n in ancestors(id)) n.fields.title,
    nodes[id]!.fields.title,
  ].join(' / ');

  Iterable<TaskNode> subtree(String id) sync* {
    final stack = [nodes[id]!];
    final seen = <String>{};
    while (stack.isNotEmpty) {
      final n = stack.removeLast();
      if (!seen.add(n.id)) throw StateError('任务路径存在循环');
      yield n;
      stack.addAll(children[n.id]?.reversed ?? const []);
    }
  }

  List<TaskNode> moveSet(String id, String listId, String? parentId) {
    final branch = subtree(id).toList();
    if (branch.any((n) => n.id == parentId)) throw StateError('不能移到自身或后代任务下');
    final parent = nodes[parentId];
    if (!isActive(nodes[id]!) ||
        lists[listId]?.archived != false ||
        (parentId != null &&
            (parent == null || parent.listId != listId || !isActive(parent)))) {
      throw StateError('目标列表或父任务不可用');
    }
    return branch;
  }

  // Cache bottom-up totals. A branch without eligible leaves contributes zero.
  (int, int)? progress(String id) {
    if (!_progress.containsKey(id)) {
      for (final node in subtree(id).toList().reversed) {
        final kids = children[node.id] ?? const [];
        var done = 0, total = 0;
        if (!hidden.contains(node.id) && node.stage != Stage.trash) {
          if (kids.isEmpty) {
            if (node.stage != Stage.archived) {
              total = settings.weighted ? node.fields.minutes ?? 1 : 1;
            }
            if (node.stage == Stage.done) done = total;
          } else {
            for (final child in kids) {
              final pair = _progress[child.id]!;
              done += pair.$1;
              total += pair.$2;
            }
          }
        }
        _progress[node.id] = (done, total);
      }
    }
    final result = _progress[id]!;
    return result.$2 == 0 ||
            !children.containsKey(id) ||
            nodes[id]!.stage == Stage.archived
        ? null
        : result;
  }

  List<TreeRow> rows({
    String? listId,
    Stage stage = Stage.active,
    String query = '',
    Set<String> collapsed = const {},
    TaskOrder order = TaskOrder.manual,
    Set<String>? matching,
    bool historical = false,
  }) {
    int byDate(String? a, String? b) => (a ?? '~').compareTo(b ?? '~');
    int byDeadline(TaskFields a, TaskFields b) {
      final left = a.dueSortKey, right = b.dueSortKey;
      if (left == null) return right == null ? 0 : 1;
      return right == null ? -1 : left.compareTo(right);
    }

    int compare(TaskNode a, TaskNode b) {
      final x = a.fields, y = b.fields;
      final result = switch (order) {
        TaskOrder.manual => 0,
        TaskOrder.planned => byDate(x.planned, y.planned),
        TaskOrder.due => byDeadline(x, y),
        TaskOrder.priority => y.priority.compareTo(x.priority),
      };
      if (result != 0) return result;
      if (stage != Stage.active) {
        final date = (b.stateUs ?? 0).compareTo(a.stateUs ?? 0);
        if (date != 0) return date;
      }
      final manual = a.position.compareTo(b.position);
      return manual != 0 ? manual : b.createdUs.compareTo(a.createdUs);
    }

    final flat =
        matching != null || query.trim().isNotEmpty || stage != Stage.active;
    final groups = <String?, List<TaskNode>>{};
    final visible = <String>{};
    for (final n in nodes.values) {
      if (listId != null && n.listId != listId) continue;
      if (historical
          ? (!lists[n.listId]!.archived || n.stage == Stage.trash)
          : (stage == Stage.active ? !isActive(n) : n.stage != stage)) {
        continue;
      }
      if (matching != null && !matching.contains(n.id)) continue;
      if (!n.fields.matches(query)) continue;
      visible.add(n.id);
    }
    // Keep descendants accessible even if their parent is in another section.
    for (final id in visible) {
      final node = nodes[id]!;
      final key = flat || !visible.contains(node.parentId)
          ? null
          : node.parentId;
      (groups[key] ??= []).add(node);
    }
    for (final siblings in groups.values) {
      siblings.sort(compare);
    }
    final stack = [
      for (final n in groups[null]?.reversed ?? const <TaskNode>[]) (n, 0),
    ];
    final result = <TreeRow>[];
    while (stack.isNotEmpty) {
      final (n, depth) = stack.removeLast();
      final kids = groups[n.id];
      result.add((node: n, depth: depth, expandable: kids != null));
      if (kids != null && !collapsed.contains(n.id)) {
        stack.addAll(kids.reversed.map((k) => (k, depth + 1)));
      }
    }
    return result;
  }
}
