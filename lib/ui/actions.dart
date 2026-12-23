part of 'inbox_page.dart';

extension _Actions on _WorkspaceState {
  void notify(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> manage(String? id, String action) async {
    try {
      if (action == '新建' || action == '改名') {
        final name = await listName(context, board.lists[id]?.name);
        if (name == null || !mounted) return;
        if (id == null) {
          final added = await store.createList(name);
          if (mounted) navigate(Section.tasks, added);
        } else {
          await store.renameList(id, name);
        }
        return;
      }
      final op = switch (action) {
        '上移' => ProjectAction.up,
        '下移' => ProjectAction.down,
        '归档列表' => ProjectAction.archive,
        '恢复列表' => ProjectAction.restore,
        _ => throw StateError('未知列表操作'),
      };
      if (op == ProjectAction.archive) {
        final ok = await confirm(
          context,
          '归档列表',
          '「${board.lists[id]!.name}」及其中的任务将移到历史项目，保留各任务的原状态。',
          '归档',
        );
        if (!ok || !mounted) return;
      }
      await store.manageList(id!, op);
      if (!mounted) return;
      if (op == ProjectAction.archive) navigate(Section.projects, null);
      if (op == ProjectAction.restore) navigate(Section.tasks, id);
    } catch (e) {
      notify(messageFor(e));
    }
  }

  Future<void> perform(TaskNode node, Command action) async {
    final id = node.id;
    try {
      switch (action) {
        case Command.depends:
          await dependencies(node);
        case Command.work:
          await workLog(node);
        case Command.alerts:
          await sourceAlerts(node.id, [Signal.plan, Signal.due]);
        case Command.repeat:
          await repeatPanel(id, node.fields.planned);
        case Command.schedule:
          await editBlock(task: node);
        case Command.expand:
          final result = await showDialog<Command>(
            context: context,
            builder: (ctx) => Dialog.fullscreen(
              child: Scaffold(
                appBar: AppBar(
                  title: const Text('任务'),
                  leading: CloseButton(onPressed: () => Navigator.pop(ctx)),
                ),
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: TaskDetail(
                      node: node,
                      board: board,
                      local: local,
                      standalone: true,
                      openBlock: (e) {
                        Navigator.pop(ctx);
                        editBlock(existing: e);
                      },
                      perform: (_, command) => Navigator.pop(ctx, command),
                    ),
                  ),
                ),
              ),
            ),
          );
          if (result != null && mounted) await perform(node, result);
        case Command.today:
        case Command.clear:
        case Command.plan:
          String? date;
          if (action == Command.today) {
            date = calendarDay(local(widget.clock().toUtc()));
          }
          if (action == Command.plan) {
            final chosen = await showDatePicker(
              context: context,
              initialDate: parseDay(node.fields.planned ?? day.today),
              currentDate: day.date,
              firstDate: DateTime(1),
              lastDate: DateTime(9999, 12, 31),
            );
            if (chosen == null || !mounted) return;
            date = calendarDay(chosen);
          }
          final updated = node.fields.withPlan(date);
          final conflicts = updated.conflicts(
            board.nodes[node.parentId]?.fields,
          );
          await store.edit(node, updated);
          if (conflicts.isNotEmpty) notify(conflicts.join(' · '));
        case Command.child:
        case Command.edit:
          final child = action == Command.child;
          final scope = !child && board.membership.containsKey(id)
              ? await chooseScope(context)
              : Scope.once;
          if (!mounted || scope == null) return;
          String? newId;
          final ok = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TaskEditor(
              today: () => local(widget.clock().toUtc()),
              displayZone: board.settings.zone,
              heading: child ? '添加子任务' : '编辑任务',
              fields: child ? const TaskFields('') : node.fields,
              parent: child ? node.fields : board.nodes[node.parentId]?.fields,
              children: child ? const [] : board.children[id] ?? const [],
              save: (fields) async {
                if (child) {
                  newId = await store.createTask(
                    fields,
                    listId: node.listId,
                    parentId: id,
                  );
                } else {
                  await store.edit(node, fields, scope: scope);
                }
              },
            ),
          );
          if (ok == true && mounted && child) reveal(newId!, node.listId);
        case Command.move:
          final dest = await destination(context, board, node);
          if (dest == null || !mounted) return;
          await store.move(id, dest.$1, dest.$2);
          if (mounted) reveal(id, dest.$1);
        case Command.up:
        case Command.down:
          await store.reorder(id, action == Command.up ? -1 : 1);
          if (mounted) reveal(id, node.listId);
        case Command.complete:
          final pending = board
              .subtree(id)
              .skip(1)
              .where(board.isActive)
              .length;
          if (pending > 0) {
            final ok = await confirm(
              context,
              '仍有未完成子任务',
              '还有 $pending 个未完成子任务，它们将保留原状态。',
              '仅完成父任务',
            );
            if (!ok || !mounted) return;
          }
          final cancel = await futureChoice({id});
          if (cancel == null || !mounted) return;
          await store.changeState(
            id,
            Transition.complete,
            cancelFuture: cancel,
          );
          notify('已完成，可在「已完成」中撤销');
        case Command.undo:
          await store.changeState(id, Transition.undo);
          notify('已撤销完成');
        case Command.archive:
        case Command.restore:
          if (node.stage == Stage.trash) {
            await store.changeState(id, Transition.restore);
            notify('已恢复本次删除的任务和子任务');
            return;
          }
          final restore = action == Command.restore;
          final count = board
              .subtree(id)
              .skip(1)
              .where(
                (n) => restore ? n.stage == Stage.archived : board.isActive(n),
              )
              .length;
          final choice = await archiveChoice(context, node, count);
          if (choice == null || !mounted) return;
          final cancel = restore
              ? false
              : await futureChoice({
                  id,
                  if (choice.children)
                    ...board.subtree(id).where(board.isActive).map((n) => n.id),
                });
          if (cancel == null || !mounted) return;
          await store.changeState(
            id,
            restore ? Transition.unarchive : Transition.archive,
            includeChildren: choice.children,
            cancelFuture: cancel,
            newPlan: restore ? choice.date : null,
            clearPlan: restore && choice.clear,
          );
          notify(restore ? '已恢复任务' : '已移入未完成存档');
        case Command.delete:
          final count = board
              .subtree(id)
              .where((n) => n.stage != Stage.trash)
              .length;
          final ok = await confirm(
            context,
            '移入回收站',
            '将「${node.fields.title}」及其子树中的 $count 个任务移入回收站，恢复时会保留原状态。',
            '移入回收站',
          );
          if (!ok || !mounted) return;
          await store.changeState(id, Transition.delete);
          notify('已移入回收站');
        case Command.history:
          final history = await store.history(id);
          if (mounted) await showHistory(context, board, history, local);
      }
    } catch (e) {
      notify(messageFor(e));
    }
  }
}
