part of 'inbox_page.dart';

extension _MobileWorkspace on _WorkspaceState {
  Widget mobileBar() => BottomNavigationBar(
    type: BottomNavigationBarType.fixed,
    selectedItemColor: pageAccent,
    unselectedItemColor: context.muted,
    selectedFontSize: 12,
    unselectedFontSize: 12,
    currentIndex: switch (section) {
      Section.home => 0,
      Section.calendar => 1,
      Section.tasks || Section.smart => 3,
      _ => 4,
    },
    onTap: (index) {
      FocusManager.instance.primaryFocus?.unfocus();
      switch (index) {
        case 0:
          navigate(Section.home, null);
        case 1:
          navigate(Section.calendar, null);
        case 2:
          capture();
        case 3:
          navigate(Section.tasks, null);
        case 4:
          scaffold.currentState?.openDrawer();
      }
    },
    items: [
      const BottomNavigationBarItem(
        icon: Icon(Icons.wb_sunny_outlined),
        label: '我的一天',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.calendar_month_outlined),
        label: '日历',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.add_circle, color: pageAccent, size: 30),
        label: '快速添加',
      ),
      const BottomNavigationBarItem(icon: Icon(Icons.checklist), label: '任务'),
      const BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: '更多'),
    ],
  );

  Future<void> syncAndroid({bool request = false}) async {
    final now = widget.clock();
    final alerts = DayView(board, now).alerts;
    try {
      final allowed = await androidChannel.invokeMethod<bool>('schedule', {
        'request': request,
        'items': [
          for (final a in alerts)
            if (a.time.isAfter(now) || a.ready(now))
              {
                'id': a.id,
                'title': a.title,
                'at': a.time.millisecondsSinceEpoch,
              },
        ],
      });
      if (!mounted) return;
      final status = allowed == false && board.routine.enabled ? 2 : 0;
      if (desktopStatus != status) {
        desktopStatus = status;
        repaint();
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      if (mounted) notify('系统提醒调度失败，请检查通知设置');
    }
  }
}
