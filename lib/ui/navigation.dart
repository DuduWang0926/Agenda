import 'package:material_ui/material_ui.dart';

const ink = Color(0xff192f34);
const accent = Color(0xff096d62);
const muted = Color(0xff607477);
const line = Color(0xffdee7e5);

class SideNavigation extends StatelessWidget {
  const SideNavigation({super.key, required this.count});
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 218,
      decoration: const BoxDecoration(
        color: Color(0xfff4f8f7),
        border: Border(right: BorderSide(color: line)),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 26),
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.view_agenda_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'Agenda',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _entry(Icons.wb_sunny_outlined, '我的一天'),
          _entry(Icons.calendar_today_outlined, '日历'),
          _entry(Icons.checklist_rounded, '任务'),
          _entry(Icons.folder_outlined, '我的列表'),
          _entry(Icons.inbox_rounded, '收件箱', active: true),
          _entry(Icons.hourglass_empty_rounded, '倒数日'),
          _entry(Icons.bar_chart_rounded, '统计'),
          _entry(Icons.inventory_2_outlined, '归档'),
          const Divider(height: 32, indent: 10, endIndent: 10, color: line),
          _entry(Icons.settings_outlined, '设置'),
        ],
      ),
    );
  }

  Widget _entry(IconData icon, String title, {bool active = false}) {
    final color = active ? accent : muted;
    return Semantics(
      enabled: active,
      selected: active,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: active ? const Color(0xffd8eee8) : null,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            Text(
              active ? count?.toString() ?? '' : '待开放',
              style: TextStyle(fontSize: active ? 14 : 11, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
