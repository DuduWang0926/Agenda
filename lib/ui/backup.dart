part of 'inbox_page.dart';

extension _BackupPanel on _WorkspaceState {
  Widget backupPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '本地备份与恢复',
        style: TextStyle(
          color: context.ink,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        '备份包含全部列表、任务、日历、日程、重复例外、订阅地址与缓存、依赖、工时、提醒、倒数日、设置与变更记录。文件未加密，请妥善保存。恢复将替换现有资料，保留本机设备标识。',
        style: context.small,
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: exportFile,
            icon: const Icon(Icons.save_alt),
            label: const Text('保存完整备份'),
          ),
          OutlinedButton.icon(
            onPressed: importFile,
            icon: const Icon(Icons.restore),
            label: const Text('预览并恢复'),
          ),
        ],
      ),
    ],
  );

  Future<void> exportFile() async {
    try {
      final data = await store.backup();
      await store.preview(data);
      if (!mounted) return;
      final path = await widget.files.save(
        'Agenda-${day.today}-${widget.clock().millisecondsSinceEpoch}.agenda',
        data,
      );
      if (path != null) notify('备份已保存并校验 · $path');
    } catch (e) {
      notify(e is StateError ? e.message : '备份失败，请检查文件路径和磁盘空间');
    }
  }

  Future<void> importFile() async {
    try {
      final file = await widget.files.open();
      if (file == null || !mounted) return;
      final data = file.data;
      final counts = await store.preview(data);
      if (!mounted) return;
      final ok = await confirm(
        context,
        '恢复预览',
        '${file.name}\n列表 ${counts["task_lists"]} · 任务 ${counts["tasks"]}\n日历 ${counts["planners"]} · 日程 ${counts["appointments"]}\n倒数日 ${counts["milestones"]} · 设置 ${counts["preferences"]} · 变更 ${counts["changes"]}\n\n系列与订阅 ${counts["cycles"]} · 前置关系 ${counts["task_edges"]} · 工时 ${counts["work_logs"]} · 执行设置 ${counts["routines"]} · 提醒记录 ${counts["alarm_marks"]}。以上为记录数，含删除标记。将覆盖当前全部资料，建议先另存当前备份。',
        '确认覆盖恢复',
      );
      if (!ok || !mounted) return;
      await store.restore(data);
      if (mounted) {
        navigate(Section.home, null);
        notify('备份已恢复');
      }
    } catch (e) {
      notify(e is FormatException ? '备份无效，未更改数据' : '无法恢复，请检查文件及本地存储');
    }
  }
}
