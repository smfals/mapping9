// 习惯编辑器 Widget 测试：
// 1) 新建模式标题与保存按钮正常渲染
// 2) 名称为空时表单校验拦截，不进入保存流程
// 3) 图标/颜色选择不会触发数组越界（回归 RangeError 0..7:8）
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focusflow/models/habit.dart';
import 'package:focusflow/pages/habit_editor_page.dart';

void main() {
  testWidgets('新建习惯：空名称提交显示校验错误', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HabitEditorPage()));
    expect(find.text('新建习惯'), findsOneWidget);
    expect(find.text('保存习惯'), findsOneWidget);

    await tester.tap(find.text('保存习惯'));
    await tester.pump();
    expect(find.text('请输入习惯名称'), findsOneWidget);
  });

  testWidgets('编辑习惯：回填既有数据且可切换图标/颜色不越界', (WidgetTester tester) async {
    final habit = Habit(
      id: 1,
      name: 'Reading30y',
      icon: '水',
      color: 0xFF2F7D6D,
      targetPerWeek: 7,
      currentStreak: 1,
      longestStreak: 1,
      createdAt: '2027-01-01',
    );

    await tester.pumpWidget(MaterialApp(home: HabitEditorPage(habit: habit)));
    expect(find.text('编辑习惯'), findsOneWidget);
    expect(find.text('Reading30y'), findsOneWidget);

    // 依次点选全部 10 个图标（含索引 8/9 的“学/睡”），回归越界缺陷
    for (final label in ['水', '读', '跑', '画', '乐', '静', '写', '芽', '学', '睡']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    // 点选最后一个颜色
    await tester.tap(find.byIcon(Icons.check).last);
    await tester.pump();

    expect(find.text('保存修改'), findsOneWidget);
  });
}
