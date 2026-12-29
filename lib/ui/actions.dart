part of 'inbox_page.dart';

extension _Actions on _WorkspaceState {
  Future<void> reorderRows(List<TreeRow> rows, int from, int to) async {
    if (from == to || from >= rows.length) return;
    final source = rows[from];
    final down = to > from;
    for (
      var i = math.min(to, rows.length - 1);
      down ? i > from : i < from;
      i += down ? -1 : 1
    ) {
      final target = rows[i];
      if (source.depth != target.depth ||
          (source.depth != 0 && source.node.parentId != target.node.parentId)) {
        continue;
      }
      try {
        await store.placeTask(source.node.id, target.node.id, after: down);
      } catch (e) {
        notify(messageFor(e));
      }
      return;
    }
  }

  Future<void> saveInline(TaskNode node, TaskFields fields) async {
    try {
      fields.validate();
      final scope = board.membership.containsKey(node.id)
          ? await chooseScope(context)
          : Scope.once;
      if (!mounted || scope == null) return;
      await store.edit(node, fields, scope: scope);
    } catch (e) {
      notify(messageFor(e));
    }
  }

  void notify(String text, {VoidCallback? undo}) {
    if (!mounted) return;
    final messenger = notices.currentState;
    if (messenger == null) return;
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          persist: false,
          actionOverflowThreshold: 0.5,
          content: Row(
            children: [
              Icon(
                undo == null ? Icons.info_outline : Icons.check_circle_outline,
                color: pageAccent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: undo == null ? null : 2,
                  overflow: undo == null ? null : TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          action: undo == null
              ? null
              : SnackBarAction(label: '撤销', onPressed: undo),
        ),
      );
  }

  Future<void> playCompletion() async {
    try {
      final ok = await _WorkspaceState.desktop.invokeMethod<bool>('completed');
      if (ok == false) debugPrint('Completion sound unavailable');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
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

  Future<void> addChild(TaskNode parent, String title) async {
    await store.createTask(
      TaskFields(title),
      listId: parent.listId,
      parentId: parent.id,
    );
  }

  Future<void> showTaskPanel(TaskNode initial, {bool addStep = false}) async {
    if (canDock && ModalRoute.of(context)!.isCurrent) {
      childRequest = addStep ? childRequest + 1 : 0;
      docked = (initial.id, initial.stage);
      repaint();
      return;
    }
    final scale = MediaQuery.textScalerOf(context);
    final previous = selection;
    selection = initial.id;
    repaint();
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: '关闭任务详情',
        barrierColor: const Color(0x22000000),
        transitionDuration: const Duration(milliseconds: 240),
        transitionBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
          child: child,
        ),
        pageBuilder: (ctx, _, _) {
          final width = MediaQuery.sizeOf(ctx).width;
          return Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              key: const ValueKey('task-panel'),
              width: mobile
                  ? width
                  : math.min(width * .9, (width * .42).clamp(380.0, 480.0)),
              height: double.infinity,
              child: Material(
                elevation: 16,
                child: ScaffoldMessenger(
                  child: Scaffold(
                    backgroundColor: ctx.dark
                        ? ctx.canvas
                        : const Color(0xfff7f8f8),
                    body: SafeArea(
                      child: Consumer(
                        builder: (context, ref, _) {
                          final live = ref.watch(_boardProvider).value ?? board;
                          final task = live.nodes[initial.id];
                          if (task == null || task.stage != initial.stage) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (ctx.mounted &&
                                  ModalRoute.of(ctx)!.isCurrent) {
                                Navigator.pop(ctx);
                              }
                            });
                          }
                          if (task == null) return const SizedBox.shrink();
                          return MediaQuery(
                            data: MediaQuery.of(context)
                                .copyWith(textScaler: scale),
                            child: TaskDetail(
                              key: ValueKey(task.id),
                              addChild: addChild,
                              childRequest: addStep ? 1 : 0,
                              saveInline: saveInline,
                              today: day.date,
                              node: task,
                              board: live,
                              local: local,
                              openBlock: (e) {
                                Navigator.pop(ctx);
                                editBlock(existing: e);
                              },
                              perform: perform,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      if (mounted) {
        selection = previous;
        repaint();
      }
    }
  }

  Future<void> perform(TaskNode node, Command action) async {
    final id = node.id;
    try {
      switch (action) {
        case Command.star:
          await saveInline(
            node,
            node.fields.withPlan(
              node.fields.planned,
              starred: !node.fields.important,
            ),
          );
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
          await showTaskPanel(node);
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
          await showTaskPanel(node, addStep: true);
        case Command.edit:
          final scope = board.membership.containsKey(id)
              ? await chooseScope(context)
              : Scope.once;
          if (!mounted || scope == null) return;
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TaskEditor(
              today: () => local(widget.clock().toUtc()),
              displayZone: board.settings.zone,
              heading: '编辑任务',
              fields: node.fields,
              parent: board.nodes[node.parentId]?.fields,
              children: board.children[id] ?? const [],
              save: (fields) => store.edit(node, fields, scope: scope),
            ),
          );
        case Command.move:
          final dest = await destination(context, board, node);
          if (dest == null || !mounted) return;
          await store.move(id, dest.$1, dest.$2);
          if (mounted && docked == null) reveal(id, dest.$1);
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
          if (pack != null && completionSound) unawaited(playCompletion());
          notify(
            '已完成 · ${node.fields.title}',
            undo: () {
              if (mounted && board.nodes[id]?.stage == Stage.done) {
                perform(board.nodes[id]!, Command.undo);
              }
            },
          );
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
        case Command.attachments:
          await attachmentDialog(id);
        case Command.history:
          final history = await store.history(id);
          if (mounted) await showHistory(context, board, history, local);
      }
    } catch (e) {
      notify(messageFor(e));
    }
  }
}
