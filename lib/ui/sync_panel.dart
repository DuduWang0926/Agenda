import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../platform/lan_sync.dart';
import '../storage/local_inbox.dart';
import 'dialogs.dart';

class SyncPanel extends StatefulWidget {
  const SyncPanel(this.sync, {super.key});
  final LanSync sync;
  @override
  State<SyncPanel> createState() => _SyncPanelState();
}

class _SyncPanelState extends State<SyncPanel> {
  final ip = TextEditingController(), fingerprint = TextEditingController();
  LanSync get s => widget.sync;
  @override
  void initState() {
    super.initState();
    unawaited(s.refresh());
  }

  @override
  void dispose() {
    ip.dispose();
    fingerprint.dispose();
    super.dispose();
  }

  Future<void> scan() async {
    var done = false;
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: const Text('扫描电脑上的配对二维码')),
          body: MobileScanner(
            errorBuilder: (_, e) =>
                const Center(child: Text('无法使用相机，请检查相机权限或返回手动连接。')),
            onDetect: (capture) {
              final value = capture.barcodes.firstOrNull?.rawValue;
              if (!done && value != null && ctx.mounted) {
                done = true;
                Navigator.pop(ctx, value);
              }
            },
          ),
        ),
      ),
    );
    if (mounted && result != null) await s.pair(result);
  }

  Future<void> resolve(SyncConflict c) async {
    String label(Map<String, dynamic> row) {
      if (row['deleted'] == 1) return '删除此记录';
      final title = row['title'] ?? row['name'] ?? '';
      return [
        '$title',
        for (final k in c.fields) '$k · ${row[k] ?? "空"}',
      ].join('\n');
    }

    final choice = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择要保留的版本'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final remote in [false, true]) ...[
                Text(
                  remote ? '另一台设备' : '本机',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                SelectableText(label(remote ? c.remote : c.local)),
                const SizedBox(height: 10),
              ],
              ExpansionTile(
                title: const Text('完整记录'),
                children: [
                  SelectableText(
                    const JsonEncoder.withIndent('  ')
                        .convert([c.local, c.remote]),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('保留本机'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('保留对端'),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    setState(() => s.choices[c.token] = choice);
    if (s.conflicts.every((e) => s.choices.containsKey(e.token))) {
      await s.sync();
    }
  }

  Widget manual() => ExpansionTile(
    title: const Text('手动连接'),
    tilePadding: EdgeInsets.zero,
    children: [
      TextField(
        controller: ip,
        decoration: InputDecoration(
          labelText: '电脑 IPv4 地址',
          hintText: s.address ?? '192.168.1.10',
        ),
        autocorrect: false,
      ),
      if (s.peer == null)
        TextField(
          controller: fingerprint,
          decoration: const InputDecoration(labelText: '电脑显示的 22 位指纹'),
          autocorrect: false,
          enableSuggestions: false,
        ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: s.busy
            ? null
            : () => s.peer == null
                  ? s.pair(
                      'agenda1 ${ip.text.trim()} ${fingerprint.text.trim()}',
                    )
                  : s.sync(ip: ip.text.trim()),
        child: const Text('连接此地址'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final paired = s.peer != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '局域网同步',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            paired
                ? '${s.host ? "Android 手机" : "Windows 电脑"} · ${s.address}'
                : '电脑和手机请连接同一网络，保持 Agenda 打开。配对后会双向同步任务、日程、订阅、设置和历史。',
          ),
          const SizedBox(height: 8),
          if (s.busy) const LinearProgressIndicator(),
          Text(
            s.error ?? s.status,
            style: TextStyle(
              color: s.error == null
                  ? null
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          if (s.discoveryError != null) Text(s.discoveryError!),
          if (s.code != null) ...[
            Text(
              '确认码  ${s.code}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (s.approving) ...[
              const Text('请核对手机显示的六位数字。仅允许自己的设备。'),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => s.approve(true),
                    child: const Text('数字一致，允许配对'),
                  ),
                  TextButton(
                    onPressed: () => s.approve(false),
                    child: const Text('拒绝'),
                  ),
                ],
              ),
            ],
          ],
          if (!paired && s.host && !s.approving) ...[
            if (s.inviting && s.pin != null) ...[
              if (s.addresses.isEmpty)
                const Text('未找到局域网地址，请连接 Wi-Fi 或有线网络后重试。')
              else ...[
                DropdownButton<String>(
                  value: s.selected,
                  isExpanded: true,
                  items: [
                    for (final a in s.addresses)
                      DropdownMenuItem(value: a, child: Text('电脑地址  $a')),
                  ],
                  onChanged: (a) => setState(() => s.selected = a),
                ),
                QrImageView(
                  data: s.invite,
                  size: 202,
                  backgroundColor: Colors.white,
                ),
                SelectableText('指纹  ${s.pin}'),
              ],
            ],
            Wrap(
              spacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: s.busy ? null : s.openInvite,
                  icon: const Icon(Icons.qr_code),
                  label: Text(s.listening ? '刷新配对码' : '配对手机'),
                ),
                if (s.listening)
                  TextButton(
                    onPressed: () => s.unlink(),
                    child: const Text('停止配对'),
                  ),
              ],
            ),
          ],
          if (!paired && !s.host) ...[
            FilledButton.icon(
              onPressed: s.busy ? null : scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('扫码配对电脑'),
            ),
          ],
          if (paired) ...[
            Text(
              '上次同步  ${s.last?.toLocal().toString().split(".").first ?? "尚未同步"}',
            ),
            Text('本机待同步  ${s.pending} 条记录（含变更历史）'),
            for (final c in s.conflicts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${c.local["title"] ?? c.local["name"] ?? c.key}'),
                subtitle: Text(
                  s.choices.containsKey(c.token) ? '已选择，等待同步' : '修改冲突，点击选择版本',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => resolve(c),
              ),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: s.busy ? null : () => s.sync(),
                  icon: const Icon(Icons.sync),
                  label: Text(s.error == null ? '立即同步' : '重试'),
                ),
                TextButton(
                  onPressed: s.busy
                      ? null
                      : () async {
                          if (await confirm(
                                context,
                                '取消配对？',
                                '将停止交换数据，保留两端已有的任务和日程。离线时请在另一端也取消配对。',
                                '取消配对',
                              ) &&
                              mounted) {
                            await s.unlink();
                          }
                        },
                  child: const Text('取消配对'),
                ),
              ],
            ),
          ],
          if (!s.host) manual(),
        ],
      );
    },
  );
}
