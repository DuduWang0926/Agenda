part of 'inbox_page.dart';

extension _AdvancedActions on _WorkspaceState {
  Future<void> chooseFilter() async {
    final source = store as LocalInbox;
    final result = await showDialog<({String action, TaskFilter? view})>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('组合筛选'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, (action: 'clear', view: null)),
            child: const Text('查看全部任务'),
          ),
          for (final view in board.filters)
            ListTile(
              selected: savedId == view.id,
              title: Text(view.name),
              subtitle: Text(
                [
                  board.lists[view.listId]?.name ?? '全部列表',
                  view.finished ? '已完成' : '未完成',
                  if (view.horizon != null) '未来 ${view.horizon} 天截止',
                  if (view.query.isNotEmpty) view.query,
                ].join(' · '),
              ),
              onTap: () => Navigator.pop(ctx, (action: 'apply', view: view)),
              trailing: PopupMenuButton<String>(
                onSelected: (op) =>
                    Navigator.pop(ctx, (action: op, view: view)),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('编辑')),
                  PopupMenuItem(value: 'remove', child: Text('删除筛选')),
                ],
              ),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, (action: 'edit', view: null)),
            child: const Text('＋ 新建组合筛选'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    final view = result.view;
    var selected = view?.id;
    var horizon = view?.horizon;
    try {
      if (result.action == 'remove') {
        if (await confirm(
          context,
          '删除筛选',
          '仅移除「${view!.name}」，保留所有任务。',
          '删除',
        )) {
          await source.saveFilter(view, remove: true);
        }
        return;
      }
      if (result.action == 'edit') {
        final value = await showDialog<TaskFilter>(
          context: context,
          builder: (_) => _FilterEditor(
            board,
            view ?? TaskFilter('', query: search.text, listId: listId),
          ),
        );
        if (value == null) return;
        selected = await source.saveFilter(value);
        horizon = value.horizon;
      }
      if (!mounted) return;
      navigate(Section.tasks, null);
      savedId = selected;
      repaint();
      if (horizon != null) await source.expand(shiftDate(day.today, horizon));
    } catch (e) {
      if (mounted) notify(messageFor(e));
    }
  }

  Future<void> attachmentDialog(String id) async {
    if (store is! LocalInbox) return;
    final source = store as LocalInbox;
    await showDialog<void>(
      context: context,
      builder: (_) => _AttachmentDialog(source, id),
    );
  }
}

class _FilterEditor extends StatefulWidget {
  const _FilterEditor(this.board, this.initial);
  final Board board;
  final TaskFilter initial;
  @override
  State<_FilterEditor> createState() => _FilterEditorState();
}

class _FilterEditorState extends State<_FilterEditor> {
  late String name = widget.initial.name,
      query = widget.initial.query,
      horizon = widget.initial.horizon?.toString() ?? '';
  late String? list = widget.initial.listId;
  late bool done = widget.initial.finished, starred = widget.initial.starred;
  late int? priority = widget.initial.priority;
  String? error;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial.id == null ? '新建组合筛选' : '编辑组合筛选'),
    content: SizedBox(
      width: 380,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: name,
              autofocus: true,
              decoration: const InputDecoration(labelText: '筛选名称'),
              onChanged: (v) => name = v,
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: '所属列表'),
              isExpanded: true,
              initialValue: list ?? '',
              items: [
                const DropdownMenuItem(value: '', child: Text('全部列表')),
                for (final p in widget.board.lists.values)
                  if (!p.archived || p.id == list)
                    DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              onChanged: (v) => list = v == '' ? null : v,
            ),
            TextFormField(
              initialValue: query,
              decoration: const InputDecoration(labelText: '关键词（标题、备注、标签）'),
              onChanged: (v) => query = v,
            ),
            TextFormField(
              initialValue: horizon,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '未来几天内截止',
                helperText: '从明天起算，留空不限日期',
              ),
              onChanged: (v) => horizon = v.trim(),
            ),
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: '优先级'),
              initialValue: priority ?? -1,
              items: [
                for (var p = -1; p <= 3; p++)
                  DropdownMenuItem(
                    value: p,
                    child: Text(p < 0 ? '不限' : priorityNames[p]),
                  ),
              ],
              onChanged: (v) => priority = v == -1 ? null : v,
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('未完成'),
                  selected: !done,
                  onSelected: (_) => setState(() => done = false),
                ),
                ChoiceChip(
                  label: const Text('已完成'),
                  selected: done,
                  onSelected: (_) => setState(() => done = true),
                ),
                FilterChip(
                  label: const Text('仅重要'),
                  selected: starred,
                  onSelected: (v) => setState(() => starred = v),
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
        onPressed: () => Navigator.pop(context),
        child: const Text('取消'),
      ),
      FilledButton(
        onPressed: () {
          final view = TaskFilter(
            name,
            id: widget.initial.id,
            listId: list,
            query: query,
            horizon: horizon.isEmpty ? null : int.tryParse(horizon) ?? 0,
            priority: priority,
            finished: done,
            starred: starred,
          );
          try {
            view.validate();
            Navigator.pop(context, view);
          } on FormatException catch (e) {
            setState(() => error = e.message);
          }
        },
        child: const Text('保存并查看'),
      ),
    ],
  );
}

class _AttachmentDialog extends StatefulWidget {
  const _AttachmentDialog(this.source, this.id);
  final LocalInbox source;
  final String id;
  @override
  State<_AttachmentDialog> createState() => _AttachmentDialogState();
}

class _AttachmentDialogState extends State<_AttachmentDialog> {
  bool busy = false;
  String? status;
  late final stream = widget.source.watchBoard();
  Future<void> run(Future<void> Function() op) async {
    setState(() {
      busy = true;
      status = null;
    });
    try {
      await op();
    } catch (e) {
      status = e is PlatformException && e.code == 'size'
          ? '单个附件不能超过 8 MB'
          : e is FormatException || e is StateError
          ? messageFor(e)
          : '操作失败，请检查文件权限与存储空间';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> add() async {
    String name;
    Uint8List bytes;
    if (Platform.isAndroid) {
      final file = await androidChannel.invokeMapMethod<String, dynamic>(
        'openAttachment',
      );
      if (file == null) return;
      name = file['name'];
      bytes = file['bytes'];
    } else {
      final file = await openFile();
      if (file == null) return;
      if (await file.length() > attachmentLimit) {
        throw const FormatException('单个附件不能超过 8 MB');
      }
      name = file.name;
      bytes = await file.readAsBytes();
    }
    await widget.source.attach(widget.id, name, bytes);
    status = '已添加 $name';
  }

  Future<void> save(AttachmentInfo file) async {
    final bytes = await widget.source.readAttachment(file.id);
    if (Platform.isAndroid) {
      if (await androidChannel.invokeMethod<String>('saveAttachment', {
            'name': file.name,
            'text': base64Encode(bytes),
          }) ==
          null) {
        return;
      }
    } else {
      final target = await getSaveLocation(suggestedName: file.name);
      if (target == null) return;
      final dest = File(target.path);
      if (await dest.exists()) throw StateError('请选择未使用的文件名');
      await dest.create(exclusive: true);
      await dest.writeAsBytes(bytes, flush: true);
    }
    status = '已另存 ${file.name}';
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Board>(
    stream: stream,
    builder: (ctx, snap) {
      final b = snap.data;
      final files =
          b?.attachments.where((item) => item.taskId == widget.id).toList() ??
          [];
      final editable =
          b != null &&
          b.nodes[widget.id] != null &&
          b.nodes[widget.id]!.stage != Stage.trash;
      return AlertDialog(
        title: Text('附件（${files.length}）'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('文件会复制到本地数据库，随任务同步和备份。单个文件最大 8 MB。'),
                for (final file in files)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(file.name),
                    subtitle: Text(
                      '${(file.size / 1024).toStringAsFixed(1)} KB · 点击另存',
                    ),
                    onTap: busy ? null : () => run(() => save(file)),
                    trailing: editable
                        ? IconButton(
                            tooltip: '移除附件',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: busy
                                ? null
                                : () => run(() async {
                                    if (await confirm(
                                      context,
                                      '移除附件',
                                      '移除「${file.name}」的副本，保留原文件。',
                                      '移除',
                                    )) {
                                      await widget.source.detach(file.id);
                                    }
                                  }),
                          )
                        : null,
                  ),
                if (busy) const LinearProgressIndicator(),
                if (status != null) Text(status!),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          if (editable)
            FilledButton(
              onPressed: busy ? null : () => run(add),
              child: const Text('添加附件'),
            ),
        ],
      );
    },
  );
}
