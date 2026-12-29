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
        '备份包含列表、任务、附件、组合筛选、日历、日程、重复例外、订阅地址与缓存、依赖、工时、提醒、倒数日、设置与变更记录。文件未加密，请妥善保存。恢复将替换现有资料，保留本机设备标识和自动备份计划。',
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
      if (autoBackup case final manager?) automaticPanel(manager),
    ],
  );

  Widget automaticPanel(AutoBackup manager) => ListenableBuilder(
    listenable: manager,
    builder: (ctx, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text('定期自动备份', style: Theme.of(ctx).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            '在本机保留最近 7 份，应用运行时执行，错过时下次打开补做。备份未加密，卸载前请另存到其他位置。',
            style: ctx.small,
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final entry in AutoBackup.intervals.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: manager.hours == entry.key,
                  onSelected: manager.busy
                      ? null
                      : (selected) {
                          if (selected) manager.configure(entry.key);
                        },
                ),
            ],
          ),
          if (manager.busy) const LinearProgressIndicator(),
          if (manager.error != null)
            Text(manager.error!, style: TextStyle(color: ctx.warning)),
          if (manager.next case final next?)
            Text('下次备份  ${stamp(next)}', style: ctx.small),
          OutlinedButton.icon(
            onPressed: manager.busy ? null : () => manager.check(force: true),
            icon: const Icon(Icons.backup_outlined),
            label: const Text('立即备份到本机'),
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('本机备份（${manager.snapshots.length}）'),
            children: [
              SelectableText(manager.folder.path, style: ctx.small),
              for (final file in manager.snapshots)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(stamp(manager.time(file))),
                  subtitle: const Text('点击预览并恢复'),
                  onTap: manager.busy ? null : () => importFile(file),
                  trailing: IconButton(
                    tooltip: '另存备份',
                    icon: const Icon(Icons.save_alt),
                    onPressed: manager.busy
                        ? null
                        : () async {
                            try {
                              final data = await file.readAsString();
                              await store.preview(data);
                              final name = await widget.files.save(
                                file.uri.pathSegments.last,
                                data,
                              );
                              if (mounted && name != null) {
                                notify('已另存备份 · $name');
                              }
                            } catch (_) {
                              if (mounted) notify('无法另存备份，请检查文件及目录权限');
                            }
                          },
                  ),
                ),
            ],
          ),
        ],
      );
    },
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

  Future<void> importFile([File? snapshot]) async {
    try {
      final file = snapshot == null
          ? await widget.files.open()
          : (
              name: snapshot.uri.pathSegments.last,
              data: await snapshot.readAsString(),
            );
      if (file == null || !mounted) return;
      final data = file.data;
      final counts = await store.preview(data);
      if (!mounted) return;
      final ok = await confirm(
        context,
        '恢复预览',
        '${file.name}\n列表 ${counts["task_lists"]} · 任务 ${counts["tasks"]}\n日历 ${counts["planners"]} · 日程 ${counts["appointments"]}\n倒数日 ${counts["milestones"]} · 设置 ${counts["preferences"]} · 变更 ${counts["changes"]}\n\n系列与订阅 ${counts["cycles"]} · 前置关系 ${counts["task_edges"]} · 工时 ${counts["work_logs"]} · 执行设置 ${counts["routines"]} · 提醒记录 ${counts["alarm_marks"]}。附件 ${counts["task_files"]} · 组合筛选 ${counts["saved_filters"]}。以上为记录数，含删除标记。将覆盖当前全部资料并取消本机配对，建议先另存当前备份。',
        '确认覆盖恢复',
      );
      if (!ok || !mounted) return;
      await lan?.unlink(remote: false);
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
