import 'package:material_ui/material_ui.dart';

import '../domain/tasks.dart';

const ink = Color(0xff242424);
const accent = Color(0xff3655b3);

extension AgendaPalette on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get ink => dark ? const Color(0xfff1f4f7) : const Color(0xff242424);
  Color get muted => dark ? const Color(0xffbec8d2) : const Color(0xff616161);
  Color get line => dark ? const Color(0xff4b5561) : const Color(0xffe1e1e1);
  Color get warning => dark ? const Color(0xffffa1ac) : const Color(0xffb42342);
  Color get panel => dark ? const Color(0xff272e37) : Colors.white;
  Color get canvas => dark ? const Color(0xff191f27) : const Color(0xfff5f5f5);
  TextStyle get small => TextStyle(fontSize: 12, color: muted);

  Color readable(Color color) {
    if (!dark) return color;
    final hsl = HSLColor.fromColor(color);
    var tone = hsl
        .withSaturation(hsl.saturation.clamp(0, .70))
        .withLightness(hsl.lightness.clamp(.72, .88));
    while (tone.toColor().computeLuminance() < .54) {
      tone = tone.withLightness(tone.lightness + .015);
    }
    return tone.toColor();
  }
}

ThemeData agendaTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final primary = dark ? const Color(0xffadc6ff) : accent;
  final border = dark ? const Color(0xff4b5561) : const Color(0xffe1e1e1);
  final scheme = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: accent,
    primary: primary,
    surface: dark ? const Color(0xff222932) : Colors.white,
    onSurface: dark ? const Color(0xfff1f4f7) : ink,
    onPrimary: dark ? const Color(0xff101922) : Colors.white,
    onSurfaceVariant: dark ? const Color(0xffbec8d2) : null,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xff151a21)
        : const Color(0xfff3f4f6),
    splashFactory: NoSplash.splashFactory,
    dividerTheme: DividerThemeData(color: border),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xff303a49) : const Color(0xfff5f7ff),
      contentTextStyle: TextStyle(color: scheme.onSurface, fontSize: 14),
      actionTextColor: primary,
      closeIconColor: scheme.onSurfaceVariant,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: dark ? border : const Color(0xffdce3f7)),
      ),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
    ),
    fontFamily: 'Segoe UI',
    fontFamilyFallback: const ['Microsoft YaHei UI', 'Microsoft YaHei'],
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: dark ? const Color(0xff778595) : border),
      ),
    ),
  );
}

enum Section {
  tasks,
  done,
  archived,
  projects,
  trash,
  home,
  events,
  settings,
  smart,
  calendar,
  review,
}

const sectionNames = [
  '任务',
  '已完成',
  '未完成存档',
  '历史项目',
  '回收站',
  '我的一天',
  '大事倒数日',
  '设置',
  '智能列表',
  '日历',
  '统计',
];
const filterNames = ['今日任务', '周计划', '月计划', '临近开始', '临近截止', '今日截止', '逾期', '未安排'];
const priorityNames = ['无优先级', '低', '中', '高'];

class SideNavigation extends StatelessWidget {
  const SideNavigation({
    super.key,
    required this.board,
    required this.search,
    required this.section,
    required this.listId,
    required this.open,
    required this.manage,
    this.logo,
    this.collapse,
    this.compact = false,
  });
  final Widget? logo;
  final bool compact;
  final VoidCallback? collapse;
  final Board board;
  final VoidCallback search;
  final Section section;
  final String? listId;
  final void Function(Section, String?) open;
  final void Function(String?, String) manage;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final mint = Color.alphaBlend(accent.withValues(alpha: .12), context.panel);
    final counts = <String, int>{};
    var total = 0;
    for (final n in board.nodes.values.where(board.isActive)) {
      counts[n.listId] = (counts[n.listId] ?? 0) + 1;
      total++;
    }
    Widget entry(
      IconData icon,
      String label, {
      Section? page,
      String? id,
      int? count,
      Widget? trailing,
    }) {
      final selected = page == section && id == listId;
      if (compact) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: IconButton(
            tooltip: label,
            onPressed: page == null ? null : () => open(page, id),
            style: IconButton.styleFrom(
              minimumSize: const Size(40, 40),
              backgroundColor: selected ? mint : Colors.transparent,
              foregroundColor: selected ? accent : context.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            icon: Icon(icon, size: 20),
          ),
        );
      }
      final color = selected
          ? accent
          : page == null
          ? const Color(0xff839593)
          : context.ink;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Material(
          color: selected ? mint : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            onTap: page == null ? null : () => open(page, id),
            borderRadius: BorderRadius.circular(5),
            child: Container(
              decoration: selected
                  ? BoxDecoration(
                      border: Border(left: BorderSide(color: accent, width: 3)),
                    )
                  : null,
              constraints: const BoxConstraints(minHeight: 39),
              padding: EdgeInsets.only(
                left: 12,
                right: trailing == null ? 12 : 0,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: page == Section.tasks && id != null ? accent : color,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (page == null)
                    Text(
                      '待开放',
                      style: TextStyle(fontSize: 11, color: context.muted),
                    ),
                  if (count != null && count > 0)
                    Text(
                      '$count',
                      style: TextStyle(fontSize: 12, color: color),
                    ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: compact ? 64 : 246,
      decoration: BoxDecoration(
        color: context.dark ? context.canvas : const Color(0xfffafafa),
        border: Border(right: BorderSide(color: context.line)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: compact
                    ? const EdgeInsets.fromLTRB(10, 12, 10, 14)
                    : const EdgeInsets.fromLTRB(8, 14, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (compact)
                      IconButton(
                        tooltip: '展开导航栏',
                        onPressed: collapse,
                        icon: Icon(Icons.menu, size: 20, color: accent),
                      )
                    else
                      Row(
                        children: [
                          const SizedBox(width: 12),
                          logo ??
                              Container(
                                width: 33,
                                height: 33,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Icon(
                                  Icons.done_rounded,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onPrimary,
                                  size: 20,
                                ),
                              ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Agenda',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: context.ink,
                                letterSpacing: -.5,
                              ),
                            ),
                          ),
                          if (collapse != null)
                            IconButton(
                              tooltip: '收起导航栏',
                              onPressed: collapse,
                              icon: Icon(
                                Icons.menu_open,
                                color: context.muted,
                                size: 19,
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    if (compact)
                      IconButton(
                        tooltip: '搜索全部任务',
                        onPressed: search,
                        icon: const Icon(Icons.search),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(7, 0, 7, 12),
                        child: Material(
                          color: context.panel,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                            side: BorderSide(color: context.line),
                          ),
                          child: InkWell(
                            onTap: search,
                            child: SizedBox(
                              height: 34,
                              child: Row(
                                children: [
                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.search,
                                    size: 18,
                                    color: context.muted,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '搜索',
                                    style: TextStyle(
                                      color: context.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Spacer(),
                                  Text('Ctrl+F', style: context.small),
                                  SizedBox(width: 10),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    entry(Icons.wb_sunny_outlined, '我的一天', page: Section.home),
                    entry(
                      Icons.home_outlined,
                      '总任务',
                      page: Section.tasks,
                      count: total,
                    ),
                    entry(
                      Icons.calendar_today_outlined,
                      '日历',
                      page: Section.calendar,
                    ),
                    entry(
                      Icons.hourglass_empty_rounded,
                      '倒数日',
                      page: Section.events,
                    ),
                    if (compact)
                      PopupMenuButton<Filter>(
                        tooltip: '智能列表',
                        offset: const Offset(46, 0),
                        icon: Icon(
                          Icons.filter_list,
                          color: section == Section.smart
                              ? accent
                              : context.ink,
                          size: 20,
                        ),
                        onSelected: (f) => open(Section.smart, f.name),
                        itemBuilder: (_) => [
                          for (final f in Filter.values)
                            CheckedPopupMenuItem(
                              value: f,
                              checked:
                                  section == Section.smart && listId == f.name,
                              child: Text(filterNames[f.index]),
                            ),
                        ],
                      )
                    else
                      ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                        dense: true,
                        initiallyExpanded: section == Section.smart,
                        leading: const Icon(Icons.filter_list, size: 19),
                        title: const Text('智能列表'),
                        children: [
                          for (final f in Filter.values)
                            entry(
                              Icons.chevron_right,
                              filterNames[f.index],
                              page: Section.smart,
                              id: f.name,
                            ),
                        ],
                      ),
                    entry(Icons.bar_chart_rounded, '统计', page: Section.review),
                    Divider(height: 24, color: context.line),
                    if (compact)
                      IconButton(
                        tooltip: '新建列表',
                        onPressed: () => manage(null, '新建'),
                        icon: const Icon(Icons.add),
                      )
                    else
                      Padding(
                        padding: EdgeInsets.fromLTRB(12, 0, 0, 6),
                        child: Text('我的列表', style: context.small),
                      ),
                    for (final l in board.lists.values.where(
                      (l) => !l.inbox && !l.archived,
                    ))
                      entry(
                        Icons.format_list_bulleted,
                        l.name,
                        page: Section.tasks,
                        id: l.id,
                        count: counts[l.id] ?? 0,
                        trailing: PopupMenuButton<String>(
                          tooltip: '管理${l.name}',
                          padding: EdgeInsets.zero,
                          iconSize: 17,
                          onSelected: (action) => manage(l.id, action),
                          itemBuilder: (_) => [
                            for (final a in ['改名', '上移', '下移', '归档列表'])
                              PopupMenuItem(value: a, child: Text(a)),
                          ],
                        ),
                      ),
                    Divider(height: 20, color: context.line),
                    if (!compact)
                      Padding(
                        padding: EdgeInsets.fromLTRB(12, 4, 0, 7),
                        child: Text('归档中心', style: context.small),
                      ),
                    entry(Icons.task_alt, '已完成', page: Section.done),
                    entry(
                      Icons.inventory_2_outlined,
                      '未完成存档',
                      page: Section.archived,
                    ),
                    entry(
                      Icons.folder_copy_outlined,
                      '历史项目',
                      page: Section.projects,
                    ),
                    entry(Icons.delete_outline, '回收站', page: Section.trash),
                    Divider(height: 20, color: context.line),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!compact)
                  Expanded(
                    child: Tooltip(
                      message: '新建列表',
                      child: TextButton.icon(
                        onPressed: () => manage(null, '新建'),
                        icon: const Icon(Icons.add),
                        label: const Text('新建列表'),
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ),
                if (!compact)
                  TextButton.icon(
                    onPressed: () => open(Section.settings, null),
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    label: const Text('设置'),
                  )
                else
                  IconButton(
                    tooltip: '设置',
                    onPressed: () => open(Section.settings, null),
                    icon: const Icon(Icons.settings_outlined, size: 20),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
