import 'package:apr_todo/views/screens/tsk_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';


import 'package:apr_todo/viewmodel/task_detail_viewmodel.dart';
import 'package:apr_todo/models/task.dart';

import 'fakeservice.dart'; // 👈 import the fake classes here

void main() {
  late TaskDetailViewModel viewModel;
  late Task task;

  setUp(() {
    viewModel = TaskDetailViewModel(FakeTaskService(), FakeRealTimeService());
    task = Task(
      id: "1",
      title: "Test Task",
      description: "Test Description",
      ownerId: "user123",
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isCompleted: false,
      sharedWith: [],
    );
  });

  Widget createTestWidget() {
    return ChangeNotifierProvider<TaskDetailViewModel>.value(
      value: viewModel,
      child: MaterialApp(
        home: TaskDetailScreen(task: task),
      ),
    );
  }

  testWidgets('shows AppBar title', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    expect(find.text('Task Details'), findsOneWidget);
  });

  testWidgets('shows task title and description in text fields', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    expect(find.widgetWithText(TextField, 'Test Task'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Test Description'), findsOneWidget);
  });

  testWidgets('shows completed checkbox unchecked by default', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, false);
  });

  testWidgets('shows not shared message if no users', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    expect(find.text('Not shared with anyone yet'), findsOneWidget);
  });
}
