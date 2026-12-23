import 'package:agenda/domain/tasks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() {
  setUpAll(tz.initializeTimeZones);
  const lists = [Project('a', '收件箱', inbox: true), Project('b', '课程')];
  TaskNode node(String id, [String? parent, Stage stage = Stage.active]) =>
      TaskNode(
        id: id,
        listId: 'a',
        parentId: parent,
        fields: TaskFields(id),
        stage: stage,
      );
  test('四层树路径，跨列表移动范围，拒绝自身与后代', () {
    final tree = Board(lists, [
      node('甲'),
      node('乙', '甲'),
      node('丙', '乙'),
      node('丁', '丙'),
    ]);
    expect(tree.path('丁'), '收件箱 / 甲 / 乙 / 丙 / 丁');
    expect(tree.moveSet('乙', 'b', null).map((n) => n.id), ['乙', '丙', '丁']);
    for (final target in ['乙', '丁']) {
      expect(() => tree.moveSet('乙', 'a', target), throwsStateError);
    }
    expect(() => tree.moveSet('乙', 'b', '甲'), throwsStateError);
    expect(tree.rows(listId: 'a', collapsed: {'乙'}).map((r) => r.node.id), [
      '甲',
      '乙',
    ]);
    expect(tree.rows(query: '丁', collapsed: {'乙'}).single.node.id, '丁');
  });
  test('只统计有效叶子，恢复后 1/2 变 1/3，分母为零隐藏', () {
    Board tree(Stage stage) => Board(lists, [
      node('根'),
      node('枝', '根'),
      node('1', '枝', Stage.done),
      node('2', '枝'),
      node('3', '根', stage),
      node('4', '根', Stage.trash),
    ]);
    expect(tree(Stage.archived).progress('根'), (1, 2));
    expect(tree(Stage.active).progress('根'), (1, 3));
    expect(
      Board(lists, [node('根'), node('1', '根', Stage.trash)]).progress('根'),
      isNull,
    );
  });
  test('父项独立完成或存档时，活动子项仍可见', () {
    for (final state in [Stage.done, Stage.archived]) {
      final tree = Board(lists, [node('甲', null, state), node('乙', '甲')]);
      expect(tree.rows().single.node.id, '乙');
      expect(tree.path('乙'), '收件箱 / 甲 / 乙');
    }
  });
  test('计划和截止以自然日校验，命名时区比较实际时刻，冲突只提示', () {
    expect(
      () => TaskFields('坏日期', planned: '2026-02-29').validate(),
      throwsFormatException,
    );
    expect(
      () => TaskFields('无日期', dueTime: '12:00').validate(),
      throwsFormatException,
    );
    expect(
      () => TaskFields(
        '无效时间',
        due: '2026-03-08',
        dueTime: '02:30',
        zone: 'America/New_York',
      ).validate(),
      throwsFormatException,
    );
    final parent = TaskFields(
      '父',
      due: '2026-12-23',
      dueTime: '18:00',
      zone: 'Asia/Shanghai',
    );
    final child = TaskFields(
      '子',
      planned: '2026-12-24',
      due: '2026-12-23',
      dueTime: '11:00',
      zone: 'UTC',
    );
    child.validate();
    expect(child.conflicts(parent), hasLength(2));
    expect(child.due, '2026-12-23');
    expect(child.deadline, DateTime.utc(2026, 12, 23, 11));
  });
  test('中间层单独存档，仍活动的后代继续计入上级进度', () {
    final tree = Board(lists, [
      node('根'),
      node('中', '根', Stage.archived),
      node('叶', '中'),
      node('已完成', '根', Stage.done),
    ]);
    expect(tree.progress('根'), (1, 2));
    expect(tree.progress('中'), isNull);
    expect(tree.rows().map((r) => r.node.id), contains('叶'));
  });
  test('混合命名时区和纯日期截止排序，未设日期排最后', () {
    final day = DateTime(2026, 12, 23);
    final zone = deviceZone(calendarDay(day), '18:00');
    final tree = Board(lists, [
      node('无'),
      const TaskNode(
        id: '全天',
        listId: 'a',
        fields: TaskFields('全天', due: '2026-12-23'),
      ),
      TaskNode(
        id: '下午',
        listId: 'a',
        fields: TaskFields(
          '下午',
          due: '2026-12-23',
          dueTime: '18:00',
          zone: zone,
        ),
      ),
      const TaskNode(
        id: '后天',
        listId: 'a',
        fields: TaskFields(
          '后天',
          due: '2026-12-25',
          dueTime: '18:00',
          zone: 'Asia/Shanghai',
        ),
      ),
    ]);
    expect(tree.rows(order: TaskOrder.due).map((r) => r.node.id), [
      '下午',
      '全天',
      '后天',
      '无',
    ]);
  });
  test('深链使用迭代遍历，折叠、进度和路径不设层数上限', () {
    final tree = Board(lists, [
      for (int i = 0; i < 2000; i++) node('$i', i == 0 ? null : '${i - 1}'),
    ]);
    expect(tree.rows().last.depth, 1999);
    expect(tree.progress('0'), (0, 1));
    expect(tree.ancestors('1999'), hasLength(1999));
  });
}
