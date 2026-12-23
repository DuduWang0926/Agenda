part of 'inbox_page.dart';

class _Planner extends StatefulWidget {
  const _Planner({required this.workspace, this.home = false});
  final _WorkspaceState workspace;
  final bool home;
  @override
  State<_Planner> createState() => _PlannerState();
}

class _PlannerState extends State<_Planner> {
  _WorkspaceState get w => widget.workspace;
  Board get board => w.board;
  DayView get day => w.day;
  int mode = 0;
  DateTime? selected;
  DateTime get date => widget.home ? day.date : selected ?? day.date;
  bool? due;
  bool get markers => !widget.home && (due ?? board.settings.showDue);
  final horizontal = ScrollController();
  late final vertical = ScrollController(initialScrollOffset: initialScroll());
  double initialScroll() {
    final lanes = board.lanes(calendarDay(date));
    return lanes.isEmpty ? 420 : math.max(0, lanes.first.top - 50).toDouble();
  }

  @override
  void dispose() {
    horizontal.dispose();
    vertical.dispose();
    super.dispose();
  }

  void jump(DateTime? value, {int? view}) {
    setState(() {
      selected = value;
      mode = view ?? mode;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && vertical.hasClients) {
        vertical.jumpTo(
          initialScroll().clamp(0, vertical.position.maxScrollExtent),
        );
      }
    });
  }

  void move(int step) => jump(
    mode == 2
        ? DateTime.utc(date.year, date.month + step)
        : date.add(Duration(days: step * [1, 7, 1, 30][mode])),
  );
  DateTime weekOf(DateTime d) =>
      d.subtract(Duration(days: (d.weekday - board.settings.weekStart) % 7));
  String weekday(DateTime d) => '周${"一二三四五六日"[d.weekday - 1]}';
  Future<void> pick() async {
    final d = await showDatePicker(
      context: context,
      currentDate: day.date,
      initialDate: date,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (mounted && d != null) jump(DateTime.utc(d.year, d.month, d.day));
  }

  Color paint(Block e) => Color(
    e.color ?? board.calendars.firstWhere((c) => c.id == e.calendarId).color,
  );
  String details(Block e) => [
    e.title,
    e.label(board.settings),
    if (e.location.isNotEmpty) e.location,
    if (e.taskId != null) board.nodes[e.taskId]!.fields.title,
  ].join(' · ');
  Widget tag(String text, Color color, VoidCallback tap, {String? tip}) =>
      Tooltip(
        message: tip ?? text,
        child: Material(
          color: color.withValues(alpha: .11),
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            onTap: tap,
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              child: Text(
                text,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
  Widget chip(Block e) => tag(
    '${e.allDay ? "全天" : minuteLabel(day.local(e.begins)).substring(11)}  ${e.title}',
    paint(e),
    () => w.editBlock(existing: e),
    tip: details(e),
  );
  Iterable<TaskNode> deadlines(String d) => board.nodes.values.where(
    (n) => board.isActive(n) && day.dueDay(n.fields) == d,
  );
  Widget deadline(TaskNode n) => tag(
    '截止 ${n.fields.deadline == null ? "" : minuteLabel(day.local(n.fields.deadline!)).substring(11)} ${n.fields.title}',
    warning,
    () => w.perform(n, Command.expand),
  );

  @override
  Widget build(BuildContext context) {
    final start = mode == 1 ? weekOf(date) : date;
    final dates = List.generate(
      mode == 1 ? 7 : 1,
      (i) => start.add(Duration(days: i)),
    );
    if (widget.home) {
      return Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '今日日程',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ink,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                tooltip: '新建日程',
                onPressed: () => w.editBlock(),
                icon: const Icon(Icons.add, size: 19),
              ),
              IconButton(
                tooltip: '打开日历',
                onPressed: () => w.navigate(Section.calendar, null),
                icon: const Icon(Icons.open_in_new, size: 17),
              ),
            ],
          ),
          Expanded(child: timeline(dates)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .35,
          ),
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 5,
                  children: [
                    IconButton(
                      tooltip: '上一个周期',
                      onPressed: () => move(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    TextButton(
                      onPressed: pick,
                      child: Text(
                        mode == 2
                            ? calendarDay(date).substring(0, 7)
                            : calendarDay(date),
                      ),
                    ),
                    IconButton(
                      tooltip: '下一个周期',
                      onPressed: () => move(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                    TextButton(
                      onPressed: () => jump(null),
                      child: const Text('今天'),
                    ),
                    for (var i = 0; i < 4; i++)
                      ChoiceChip(
                        showCheckmark: false,
                        selected: mode == i,
                        label: Text(['日', '周', '月', '日程列表'][i]),
                        onSelected: (_) => jump(date, view: i),
                      ),
                    FilledButton.icon(
                      onPressed: () => w.editBlock(
                        start: date.add(const Duration(hours: 9)),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('新建日程'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final c in board.calendars)
                      FilterChip(
                        label: Text(
                          c.name,
                          style: TextStyle(color: Color(c.color)),
                        ),
                        selected: c.visible,
                        selectedColor: Color(c.color).withValues(alpha: .12),
                        onSelected: (_) async {
                          try {
                            await w.store.saveCalendar(c.toggle());
                          } catch (e) {
                            w.notify(messageFor(e));
                          }
                        },
                        deleteIcon: const Icon(Icons.edit_outlined, size: 15),
                        deleteButtonTooltipMessage: '编辑日历',
                        onDeleted: () => w.editCalendar(c),
                      ),
                    IconButton(
                      tooltip: '新建日历',
                      onPressed: () => w.editCalendar(),
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                    ),
                    FilterChip(
                      label: const Text('截止标记'),
                      selected: markers,
                      onSelected: (v) => setState(() => due = v),
                    ),
                    Text(
                      board.settings.zone.isEmpty
                          ? '本机时区'
                          : board.settings.zone,
                      style: small,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Divider(color: line),
        Expanded(
          child: switch (mode) {
            2 => month(),
            3 => agenda(),
            _ => timeline(dates),
          },
        ),
      ],
    );
  }

  Widget agenda() => ListView.builder(
    key: ValueKey(date),
    itemCount: 30,
    itemBuilder: (_, i) {
      final d = date.add(Duration(days: i)), key = calendarDay(d);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () => jump(d, view: 0),
                child: Text('$key  ${weekday(d)}'),
              ),
              IconButton(
                tooltip: '添加日程',
                icon: const Icon(Icons.add, size: 16),
                onPressed: () =>
                    w.editBlock(start: d.add(const Duration(hours: 9))),
              ),
            ],
          ),
          if (markers)
            for (final n in deadlines(key)) deadline(n),
          for (final e in board.onDay(key))
            ListTile(
              leading: Icon(
                e.allDay ? Icons.event : Icons.schedule,
                color: paint(e),
              ),
              title: Text(e.title),
              subtitle: Text(details(e)),
              onTap: () => w.editBlock(existing: e),
            ),
          const Divider(height: 1, color: line),
        ],
      );
    },
  );

  Widget month() {
    final first = weekOf(DateTime.utc(date.year, date.month));
    final days = DateTime.utc(
      date.year,
      date.month + 1,
    ).difference(first).inDays;
    return LayoutBuilder(
      builder: (_, size) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: horizontal,
        child: SizedBox(
          width: math.max(size.maxWidth, 700),
          child: GridView.builder(
            key: ValueKey(first),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 130,
            ),
            itemCount: ((days + 6) ~/ 7) * 7,
            itemBuilder: (_, i) {
              final d = first.add(Duration(days: i)), key = calendarDay(d);
              final items = [
                for (final e in board.onDay(key).where((e) => e.allDay))
                  chip(e),
                if (markers)
                  for (final n in deadlines(key)) deadline(n),
                for (final e in board.onDay(key).where((e) => !e.allDay))
                  chip(e),
              ];
              return Material(
                color: key == day.today
                    ? mint
                    : d.month == date.month
                    ? Colors.white
                    : const Color(0xfff4f6f6),
                child: InkWell(
                  onTap: () => jump(d, view: 0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: Border.all(color: line, width: .5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${d.day}  ${weekday(d)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: d.month == date.month ? ink : muted,
                          ),
                        ),
                        ...items.take(2),
                        if (items.length > 2)
                          Text('另有 ${items.length - 2} 项', style: small),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget timeline(List<DateTime> dates) => LayoutBuilder(
    builder: (_, size) {
      final keys = dates.map(calendarDay).toList();
      final width = math.max(size.maxWidth, 48 + keys.length * 105.0);
      final cell = (width - 48) / keys.length;
      final upper = [
        for (final k in keys) board.onDay(k).where((e) => e.allDay).toList(),
      ];
      final dueRows = [
        for (final k in keys) markers ? deadlines(k).toList() : <TaskNode>[],
      ];
      Widget strip(String label, List<List<Widget>> rows) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 48, child: Text(label, style: small)),
          for (final r in rows)
            SizedBox(
              width: cell,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: r,
              ),
            ),
        ],
      );
      return Scrollbar(
        controller: horizontal,
        thumbVisibility: width > size.maxWidth,
        child: SingleChildScrollView(
          controller: horizontal,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Column(
              children: [
                if (!widget.home)
                  strip('', [
                    for (final d in dates)
                      [
                        TextButton(
                          onPressed: () => jump(d, view: 0),
                          child: Text(
                            '${calendarDay(d).substring(5)} ${weekday(d)}',
                            style: TextStyle(
                              color: calendarDay(d) == day.today ? accent : ink,
                            ),
                          ),
                        ),
                      ],
                  ]),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: size.maxHeight * .32),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      children: [
                        if (!widget.home || upper.any((r) => r.isNotEmpty))
                          strip('全天', [
                            for (final r in upper) r.map(chip).toList(),
                          ]),
                        if (markers)
                          strip('截止', [
                            for (final r in dueRows) r.map(deadline).toList(),
                          ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Scrollbar(
                    controller: vertical,
                    child: SingleChildScrollView(
                      controller: vertical,
                      child: SizedBox(
                        height: 1440,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 48,
                              child: Column(
                                children: [
                                  for (var h = 0; h < 24; h++)
                                    SizedBox(
                                      height: 60,
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: Text(
                                          '${h.toString().padLeft(2, "0")}:00',
                                          style: small,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            for (var i = 0; i < keys.length; i++)
                              SizedBox(
                                width: cell,
                                child: Stack(
                                  children: [
                                    for (var h = 0; h < 24; h++)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        top: h * 60.0,
                                        height: 60,
                                        child: InkWell(
                                          onTap: () => w.editBlock(
                                            start: dates[i].add(
                                              Duration(hours: h),
                                            ),
                                          ),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              border: Border(
                                                top: BorderSide(color: line),
                                                left: BorderSide(color: line),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    for (final lane in board.lanes(keys[i]))
                                      tile(lane, cell),
                                    if (keys[i] == day.today)
                                      Positioned(
                                        top:
                                            day.local(day.now).hour * 60.0 +
                                            day.local(day.now).minute,
                                        left: 0,
                                        right: 0,
                                        child: const IgnorePointer(
                                          child: Divider(
                                            height: 1,
                                            color: warning,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget tile(Lane slot, double width) {
    final e = slot.block, c = paint(e);
    final height = math.max(1, slot.bottom - slot.top).toDouble();
    final label = [
      minuteLabel(day.local(e.begins)).substring(11),
      e.title,
      if (e.location.isNotEmpty) e.location,
      if (e.taskId != null) board.nodes[e.taskId]!.fields.title,
    ].join(' · ');
    return Positioned(
      top: slot.top.toDouble(),
      height: height,
      left: width * slot.column / slot.columns,
      width: width / slot.columns,
      child: Tooltip(
        message: details(e),
        child: Material(
          color: Color.alphaBlend(c.withValues(alpha: .14), Colors.white),
          child: InkWell(
            onTap: () => w.editBlock(existing: e),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c, width: 3)),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: c,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: math.max(1, height ~/ 18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
