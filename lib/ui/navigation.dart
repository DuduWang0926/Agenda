import 'package:material_ui/material_ui.dart';

import '../domain/tasks.dart';

const ink = Color(0xff242424);
const accent = Color(0xff3655b3);
const muted = Color(0xff616161);
const line = Color(0xffe1e1e1);
const mint = Color(0xffe5ebfa);
const warning = Color(0xffb42342);
const small = TextStyle(fontSize: 12, color: muted);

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
    this.collapse,
    this.compact = false,
  });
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
    final mint = Color.alphaBlend(accent.withValues(alpha: .12), Colors.white);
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
              foregroundColor: selected ? accent : ink,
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
          : ink;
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
                    color: page == Section.tasks ? accent : color,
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
                    const Text(
                      '待开放',
                      style: TextStyle(fontSize: 11, color: muted),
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
      decoration: const BoxDecoration(
        color: Color(0xfffafafa),
        border: Border(right: BorderSide(color: line)),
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
                          Container(
                            width: 33,
                            height: 33,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.done_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Agenda',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ink,
                                letterSpacing: -.5,
                              ),
                            ),
                          ),
                          if (collapse != null)
                            IconButton(
                              tooltip: '收起导航栏',
                              onPressed: collapse,
                              icon: const Icon(
                                Icons.menu_open,
                                color: muted,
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
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                            side: const BorderSide(color: line),
                          ),
                          child: InkWell(
                            onTap: search,
                            child: const SizedBox(
                              height: 34,
                              child: Row(
                                children: [
                                  SizedBox(width: 10),
                                  Icon(Icons.search, size: 18, color: muted),
                                  SizedBox(width: 8),
                                  Text(
                                    '搜索',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Spacer(),
                                  Text('Ctrl+F', style: small),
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
                          color: section == Section.smart ? accent : ink,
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
                    const Divider(height: 24, color: line),
                    if (compact)
                      IconButton(
                        tooltip: '新建列表',
                        onPressed: () => manage(null, '新建'),
                        icon: const Icon(Icons.add),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.fromLTRB(12, 0, 0, 6),
                        child: Text('我的列表', style: small),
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
                    const Divider(height: 20, color: line),
                    if (!compact)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(12, 4, 0, 7),
                        child: Text('归档中心', style: small),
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
                    const Divider(height: 20, color: line),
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
