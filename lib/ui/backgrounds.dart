part of 'inbox_page.dart';

const _classics = {'agenda': ('Agenda 绿', 0xfff5f8f7, 0xff096d62)};

extension _StyleOptions on _WorkspaceState {
  Map<String, StyleColors> get _lights => pack?.lights ?? const {};
  Map<String, StyleColors> get _gradients => pack?.gradients ?? const {};
  Map<String, String> get _photos => pack?.photos ?? const {};
  Map<String, String> get _wallpapers => {
    'agenda': 'Agenda 绿',
    'blue': '经典蓝',
    for (final e in _gradients.entries) e.key: e.value.$1,
    for (final e in _lights.entries) e.key: e.value.$1,
    ..._photos,
  };
  bool available(String? id) =>
      id == 'agenda' ||
      id == 'blue' ||
      _lights.containsKey(id) ||
      _gradients.containsKey(id) ||
      _photos.containsKey(id);
  void togglePack(bool enabled) {
    pack = enabled ? StylePack.load(widget.styleDirectory) : null;
    packError = enabled && pack == null;
    repaint();
    savePreferences();
  }

  Widget packSettings() => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: const Text('MSToDo Style DLC'),
    secondary: const Icon(Icons.extension_outlined),
    subtitle: Text(
      pack != null
          ? '已启用 · 24 套扩展主题和可选完成提示音'
          : packError
          ? '文件缺失或无效，请检查 ${widget.styleDirectory.path}'
          : '将 dlc 文件夹复制到 agenda.exe 同级目录后开启',
      style: small,
    ),
    value: pack != null,
    onChanged: togglePack,
  );
  BoxDecoration _surface(String id, {bool preview = false}) {
    final light = _lights[id] ?? _classics[id];
    if (light != null) {
      return BoxDecoration(
        color: Color(light.$2),
        border: preview ? Border.all(color: Color(light.$3), width: 2) : null,
      );
    }
    final gradient = _gradients[id];
    if (gradient != null) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(gradient.$2), Color(gradient.$3)],
        ),
      );
    }
    return BoxDecoration(
      color: _blue,
      image: !_photos.containsKey(id)
          ? null
          : DecorationImage(
              image: FileImage(pack!.photo(id, thumb: preview)),
              fit: BoxFit.cover,
              colorFilter: preview
                  ? null
                  : const ColorFilter.mode(
                      Color(0x550a162a),
                      BlendMode.srcOver,
                    ),
              onError: (_, _) {},
            ),
    );
  }
}

Widget _glass(Widget child, {bool calendar = false, bool full = false}) {
  final corners = BorderRadius.circular(full ? 0 : 10);
  return ClipRRect(
    borderRadius: corners,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Material(
        key: calendar ? const ValueKey('calendar-glass') : null,
        color: full ? const Color(0xa6ebedef) : const Color(0xd9f4f5f6),
        child: child,
      ),
    ),
  );
}

const _blue = Color(0xff486ba4);

extension _Backgrounds on _WorkspaceState {
  String get backgroundKey => '${section.name}/${filter?.name ?? listId ?? ""}';
  String get baseTheme =>
      available(globalBackground) ? globalBackground! : 'agenda';
  String get backgroundId {
    final id = backgrounds[backgroundKey];
    return available(id) ? id! : baseTheme;
  }

  Color get pageAccent {
    final palette = _lights[backgroundId] ?? _classics[backgroundId];
    return palette == null ? accent : Color(palette.$3);
  }

  bool get hasBackground =>
      section != Section.calendar &&
      section != Section.review &&
      (_photos.containsKey(backgroundId) ||
          _gradients.containsKey(backgroundId) ||
          backgroundId == 'blue');
  TextStyle get backgroundLabel => hasBackground
      ? small.copyWith(
          color: Colors.white,
          shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
        )
      : small;
  BoxDecoration workspaceDecoration() => _surface(backgroundId);
  Widget workspaceSurface(Widget content) {
    if (section == Section.calendar || section == Section.review) {
      return _glass(content, calendar: section == Section.calendar, full: true);
    }
    return content;
  }

  Widget dashboardSurface() {
    final content = dashboard();
    if (section != Section.settings) return content;
    return _glass(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: content,
      ),
    );
  }

  Widget themeSettings() => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.palette_outlined),
    title: const Text('全局主题'),
    subtitle: Text(
      backgrounds.values.any(available) ? '自定义' : _wallpapers[baseTheme]!,
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => chooseBackground(global: true),
  );

  Future<void> chooseBackground({bool global = false}) async {
    final key = backgroundKey;
    final selected = global ? baseTheme : backgroundId;
    final result = await showDialog<String>(
      context: context,
      barrierColor: const Color(0x26000000),
      builder: (ctx) => Dialog(
        alignment: Alignment.topRight,
        insetPadding: const EdgeInsets.fromLTRB(12, 62, 22, 16),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        constraints: const BoxConstraints(maxWidth: 336),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      global ? '全局主题' : '更换背景',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (global)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('选择后统一应用到所有页面和列表，清除单页设置。', style: small),
                ),
              if (pack == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text('更多主题需安装并开启 MSToDo Style DLC', style: small),
                ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 5,
                childAspectRatio: 1,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final entry in _wallpapers.entries)
                    Tooltip(
                      message: entry.value,
                      child: Semantics(
                        label: entry.value,
                        selected: selected == entry.key,
                        button: true,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              width: 2,
                              color: selected == entry.key
                                  ? const Color(0xff0067b8)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: Ink(
                              decoration: _surface(entry.key, preview: true),
                              child: InkWell(
                                onTap: () => Navigator.pop(ctx, entry.key),
                                child: _classics.containsKey(entry.key)
                                    ? Center(
                                        child: Text(
                                          'Aa',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(
                                              _classics[entry.key]!.$3,
                                            ),
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (pack == null)
                    for (var i = 0; i < StylePack.count; i++)
                      const Tooltip(
                        message: '需开启 MSToDo Style DLC',
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xffedf0f3),
                              borderRadius: BorderRadius.all(
                                Radius.circular(4),
                              ),
                            ),
                            child: SizedBox.square(
                              dimension: 44,
                              child: Center(child: Text('DLC', style: small)),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              TextButton.icon(
                onPressed: () => Navigator.pop(ctx, ''),
                icon: const Icon(Icons.restore, size: 18),
                label: Text(
                  !global && available(globalBackground) ? '跟随全局主题' : '恢复默认背景',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    if (global) {
      globalBackground = result.isEmpty ? null : result;
      backgrounds.clear();
    } else if (result.isEmpty || result == globalBackground) {
      backgrounds.remove(key);
    } else {
      backgrounds[key] = result;
    }
    repaint();
    savePreferences();
  }
}
