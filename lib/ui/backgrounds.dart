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
    photoAccents.clear();
    loadPhotoAccent();
    if (usePackIcon) unawaited(syncIcon());
    repaint();
    savePreferences();
  }

  Future<void> syncIcon() async {
    iconError = false;
    final icon = usePackIcon ? pack?.icon : null;
    try {
      final ok = await _WorkspaceState.desktop.invokeMethod<bool>(
        'appIcon',
        icon ?? Uint8List(0),
      );
      if (ok == true) return;
    } on MissingPluginException {
      // Older Windows runner.
    } on PlatformException {
      // Keep the built-in icon when the platform cannot decode the file.
    }
    if (mounted && icon != null && usePackIcon && pack?.icon == icon) {
      iconError = true;
      repaint();
    }
  }

  Widget iconSettings() => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    secondary: Icon(Icons.apps_rounded, color: pageAccent),
    title: const Text('使用 Microsoft To Do 图标'),
    subtitle: Text(
      pack?.icon == null || iconError
          ? '无法加载图标，请检查扩展中的 app.png 和程序版本'
          : '同时更换窗口、任务栏、托盘和左上角图标',
      style: context.small,
    ),
    value: usePackIcon && pack?.icon != null && !iconError,
    onChanged: pack?.icon == null
        ? null
        : (enabled) {
            usePackIcon = enabled;
            unawaited(syncIcon());
            repaint();
            savePreferences();
          },
  );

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
      style: context.small,
    ),
    value: pack != null,
    onChanged: togglePack,
  );
  BoxDecoration _surface(String id, {bool preview = false}) {
    final light = _lights[id] ?? _classics[id];
    if (light != null) {
      return BoxDecoration(
        color: context.dark
            ? Color.alphaBlend(
                Color(light.$3).withValues(alpha: .12),
                const Color(0xff10151b),
              )
            : Color(light.$2),
        border: preview
            ? Border.all(color: context.readable(Color(light.$3)), width: 2)
            : null,
      );
    }
    final gradient = _gradients[id];
    if (gradient != null) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (final stop in [gradient.$2, gradient.$3])
              context.dark
                  ? Color.alphaBlend(const Color(0x9909111b), Color(stop))
                  : Color(stop),
          ],
        ),
      );
    }
    return BoxDecoration(
      color: context.dark ? const Color(0xff203856) : _blue,
      image: !_photos.containsKey(id)
          ? null
          : DecorationImage(
              image: FileImage(pack!.photo(id, thumb: preview)),
              fit: BoxFit.cover,
              colorFilter: preview
                  ? null
                  : ColorFilter.mode(
                      context.dark
                          ? const Color(0x990a1220)
                          : const Color(0x550a162a),
                      BlendMode.srcOver,
                    ),
              onError: (_, _) {},
            ),
    );
  }
}

Widget _glass(
  BuildContext context,
  Widget child, {
  bool calendar = false,
  bool full = false,
}) {
  final corners = BorderRadius.circular(full ? 0 : 10);
  return ClipRRect(
    borderRadius: corners,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Material(
        key: calendar ? const ValueKey('calendar-glass') : null,
        color: context.dark
            ? (full ? const Color(0xca131a23) : const Color(0xe41e252e))
            : full
            ? const Color(0xa6ebedef)
            : const Color(0xd9f4f5f6),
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

  bool get glassTheme =>
      section == Section.calendar || section == Section.review;
  bool get themedGlassText =>
      glassTheme &&
      (_photos.containsKey(backgroundId) ||
          _gradients.containsKey(backgroundId));

  void loadPhotoAccent() {
    final source = pack;
    final id = backgroundId;
    if (source == null ||
        !source.photos.containsKey(id) ||
        photoAccents.containsKey(id)) {
      return;
    }
    photoAccents[id] = fallbackAccent;
    unawaited(
      wallpaperAccent(source.photo(id, thumb: true)).then((color) {
        if (!mounted || source != pack) return;
        photoAccents[id] = color;
        if (backgroundId == id) repaint();
      }),
    );
  }

  Color get pageAccent => context.readable(_lightAccent);
  Color get _lightAccent {
    final id = backgroundId;
    if (_photos.containsKey(id)) return photoAccents[id] ?? fallbackAccent;
    final gradient = _gradients[id];
    if (gradient != null) {
      // Darken the gradient hue for legibility on the light glass surface.
      final hue = HSLColor.fromColor(Color(gradient.$2));
      return hue.withLightness(math.min(.34, hue.lightness)).toColor();
    }
    final palette = _lights[id] ?? _classics[id];
    return palette == null ? accent : Color(palette.$3);
  }

  bool get hasBackground =>
      !glassTheme &&
      (_photos.containsKey(backgroundId) ||
          _gradients.containsKey(backgroundId) ||
          backgroundId == 'blue');
  TextStyle get backgroundLabel => hasBackground
      ? context.small.copyWith(
          color: Colors.white,
          shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
        )
      : context.small;
  BoxDecoration workspaceDecoration() => _surface(backgroundId);
  Widget workspaceSurface(Widget content) {
    if (glassTheme) {
      return _glass(
        context,
        content,
        calendar: section == Section.calendar,
        full: true,
      );
    }
    return content;
  }

  Widget dashboardSurface() {
    final content = dashboard();
    if (section != Section.settings) return content;
    return _glass(
      context,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: content,
      ),
    );
  }

  Widget appearanceSettings() => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.brightness_6_outlined),
    title: const Text('外观模式'),
    trailing: DropdownButtonHideUnderline(
      child: DropdownButton<ThemeMode>(
        key: const ValueKey('appearance'),
        value: ref.watch(_appearance),
        items: const [
          DropdownMenuItem(value: ThemeMode.light, child: Text('浅色')),
          DropdownMenuItem(value: ThemeMode.dark, child: Text('深色')),
          DropdownMenuItem(value: ThemeMode.system, child: Text('跟随系统')),
        ],
        onChanged: (mode) {
          if (mode == null) return;
          ref.read(_appearance.notifier).select(mode);
          unawaited(syncAppearance(mode));
          savePreferences();
        },
      ),
    ),
  );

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
        backgroundColor: ctx.panel,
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
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('选择后统一应用到所有页面和列表，清除单页设置。', style: context.small),
                ),
              if (!mobile && pack == null)
                Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    '更多主题需安装并开启 MSToDo Style DLC',
                    style: context.small,
                  ),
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
                                  ? ctx.readable(const Color(0xff0067b8))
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
                                            color: ctx.readable(
                                              Color(_classics[entry.key]!.$3),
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
                  if (!mobile && pack == null)
                    for (var i = 0; i < StylePack.count; i++)
                      Tooltip(
                        message: '需开启 MSToDo Style DLC',
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: ctx.dark
                                  ? ctx.canvas
                                  : const Color(0xffedf0f3),
                              borderRadius: BorderRadius.all(
                                Radius.circular(4),
                              ),
                            ),
                            child: SizedBox.square(
                              dimension: 44,
                              child: Center(
                                child: Text('DLC', style: context.small),
                              ),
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
    loadPhotoAccent();
    repaint();
    savePreferences();
  }
}
