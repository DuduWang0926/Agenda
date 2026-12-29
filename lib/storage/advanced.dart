part of 'local_inbox.dart';

extension AdvancedTasks on LocalInbox {
  Future<List<TaskFilter>> _filters() async => [
    for (final r in await (db.select(
      db.savedFilters,
    )..where((r) => r.deleted.not())).get())
      TaskFilter(
        r.name,
        id: r.id,
        listId: r.listId,
        query: r.query,
        horizon: r.horizon,
        priority: r.priority,
        finished: r.finished,
        starred: r.starred,
      ),
  ];

  Future<String> saveFilter(TaskFilter value, {bool remove = false}) =>
      db.transaction(() async {
        value.validate();
        final old = value.id == null
            ? null
            : await (db.select(
                db.savedFilters,
              )..where((r) => r.id.equals(value.id!))).getSingle();
        if (old?.deleted == true) throw StateError('此筛选已删除');
        final row = SavedFilter(
          id: old?.id ?? newId(),
          createdUs: old?.createdUs ?? _time,
          updatedUs: _time,
          version: (old?.version ?? 0) + 1,
          modifiedBy: deviceId,
          deleted: remove,
          name: value.name.trim(),
          query: value.query.trim(),
          listId: value.listId,
          priority: value.priority,
          finished: value.finished,
          starred: value.starred,
          horizon: value.horizon,
        );
        await db.into(db.savedFilters).insertOnConflictUpdate(row);
        await _log('filter', old?.toJson(), row.toJson());
        if (!remove && value.horizon != null) {
          await _expand(shiftDate(await _today(), value.horizon!));
        }
        return row.id;
      });

  // Keep binary content out of board refreshes and the change history.
  Future<List<AttachmentInfo>> _attachments() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT id,task_id,name,size FROM task_files WHERE deleted=0 ORDER BY created_us',
            )
            .get())
      (
        id: r.read<String>('id'),
        taskId: r.read<String>('task_id'),
        name: r.read<String>('name'),
        size: r.read<int>('size'),
      ),
  ];
  Future<String> attach(String taskId, String name, List<int> bytes) =>
      db.transaction(() async {
        if (bytes.length > attachmentLimit) {
          throw const FormatException('单个附件不能超过 8 MB');
        }
        final task = await (db.select(
          db.tasks,
        )..where((r) => r.id.equals(taskId))).getSingle();
        if (task.deleted) throw StateError('任务已删除');
        final row = TaskFile(
          id: newId(),
          createdUs: _time,
          updatedUs: _time,
          modifiedBy: deviceId,
          version: 1,
          deleted: false,
          taskId: taskId,
          name: attachmentName(name),
          size: bytes.length,
          content: base64Encode(bytes),
          digest: sha256.convert(bytes).toString(),
        );
        await db.into(db.taskFiles).insert(row);
        await _log('attachment', null, row.toJson()..remove('content'));
        return row.id;
      });
  List<int> _verifyFile(TaskFile row) {
    attachmentName(row.name);
    if (row.size < 0 ||
        row.size > attachmentLimit ||
        row.content.length != ((row.size + 2) ~/ 3) * 4) {
      throw const FormatException('附件大小无效');
    }
    final bytes = base64Decode(row.content);
    if (bytes.length != row.size ||
        sha256.convert(bytes).toString() != row.digest) {
      throw const FormatException('附件内容校验失败');
    }
    return bytes;
  }

  Future<TaskFile> _file(String id) => (db.select(
    db.taskFiles,
  )..where((r) => r.id.equals(id) & r.deleted.not())).getSingle();
  Future<List<int>> readAttachment(String id) async =>
      _verifyFile(await _file(id));
  Future<void> detach(String id) => db.transaction(() async {
    final old = await _file(id);
    final row = old.copyWith(
      content: '',
      size: 0,
      digest: sha256.convert([]).toString(),
      deleted: true,
      modifiedBy: deviceId,
      updatedUs: _time,
      version: old.version + 1,
    );
    await db.update(db.taskFiles).replace(row);
    await _log(
      'attachment',
      old.toJson()..remove('content'),
      row.toJson()..remove('content'),
    );
  });
}
