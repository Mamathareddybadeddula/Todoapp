import 'package:apr_todo/models/task.dart';
import 'package:apr_todo/services/task_service.dart';
import 'package:apr_todo/services/real_time_service.dart';

// Fake TaskService
class FakeTaskService implements TaskService {
  @override
  Future<String> createTask(Task task) async => task.id;

  @override
  Future<void> deleteTask(String taskId) async {}

  @override
  Stream<List<Task>> getTasks(String userId) => Stream.value([]);

  @override
  Future<void> shareTask(String taskId, String userId) async {}

  @override
  Future<void> updateTask(Task task) async {}
}

// Fake RealTimeService
class FakeRealTimeService implements RealTimeService {
  @override
  Stream<Map<String, dynamic>> watchTaskUpdates(String taskId) =>
      Stream.value({});

  @override
  Future<void> sendTaskUpdate(String taskId, Map<String, dynamic> update) async {}
}
