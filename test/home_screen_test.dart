import 'package:flutter_test/flutter_test.dart';
import 'package:apr_todo/models/task.dart';
import 'package:apr_todo/viewmodel/task_list_viewmodel.dart';
import 'package:apr_todo/services/task_service.dart';
import 'package:apr_todo/services/real_time_service.dart';

// Fake TaskService
class FakeTaskService implements TaskService {
  final List<Task> _storage = [];

  @override
  Future<String> createTask(Task task) async {
    _storage.add(task);
    return task.id;
  }

  @override
  Stream<List<Task>> getTasks(String userId) {
    return Stream.value(_storage);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _storage.removeWhere((t) => t.id == taskId);
  }

  @override
  Future<void> shareTask(String taskId, String userId) async {}

  @override
  Future<void> updateTask(Task task) async {}
}

// Fake RealTimeService
class FakeRealTimeService implements RealTimeService {
  @override
  Stream<Map<String, dynamic>> watchTaskUpdates(String taskId) {
    return Stream.value({});
  }

  @override
  Future<void> sendTaskUpdate(String taskId, Map<String, dynamic> update) async {}
}

void main() {
  late TaskListViewModel viewModel;
  late FakeTaskService taskService;
  late FakeRealTimeService realTimeService;

  setUp(() {
    taskService = FakeTaskService();
    realTimeService = FakeRealTimeService();
    viewModel = TaskListViewModel(taskService, realTimeService);
  });

  test('Initial state is empty', () {
    expect(viewModel.tasks, isEmpty);
    expect(viewModel.isLoading, false);
    expect(viewModel.error, null);
  });

  test('createTask adds a task to the list', () async {
    final task = Task(
      id: '1',
      title: 'Test Task',
      description: 'This is a test',
      ownerId: 'user123',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await viewModel.createTask(task);

    // Manually load tasks from service
    viewModel.loadTasks('user123');
    await Future.delayed(Duration.zero);

    expect(viewModel.tasks.length, 1);
    expect(viewModel.tasks.first.title, 'Test Task');
  });

  test('loadTasks sets tasks from service', () async {
    final task = Task(
      id: '2',
      title: 'Load Task',
      description: 'Load test',
      ownerId: 'user123',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await taskService.createTask(task);

    viewModel.loadTasks('user123');
    await Future.delayed(Duration.zero);

    expect(viewModel.tasks.length, 1);
    expect(viewModel.tasks.first.title, 'Load Task');
    expect(viewModel.isLoading, false);
    expect(viewModel.error, null);
  });

  test('deleteTask removes a task', () async {
    final task = Task(
      id: '3',
      title: 'Delete Task',
      description: 'Delete test',
      ownerId: 'user123',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await taskService.createTask(task);

    viewModel.loadTasks('user123');
    await Future.delayed(Duration.zero);
    expect(viewModel.tasks.length, 1);

    await viewModel.deleteTask('3');

    viewModel.loadTasks('user123');
    await Future.delayed(Duration.zero);
    expect(viewModel.tasks, isEmpty);
  });
}
