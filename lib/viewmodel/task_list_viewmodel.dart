import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/real_time_service.dart';

class TaskListViewModel extends ChangeNotifier {
  final TaskService _taskService;
  final RealTimeService _realTimeService;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  TaskListViewModel(this._taskService, this._realTimeService);

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadTasks(String userId) {
    _isLoading = true;
    notifyListeners();

    _taskService.getTasks(userId).listen(
            (updatedTasks) {
          _tasks = updatedTasks;
          _isLoading = false;
          _error = null;
          notifyListeners();


          for (final task in _tasks) {
            _setupRealTimeListener(task);
          }
        },
        onError: (e) {
          _isLoading = false;
          _error = e.toString();
          notifyListeners();
        }
    );
  }

  void _setupRealTimeListener(Task task) {
    _realTimeService.watchTaskUpdates(task.id).listen((update) {
      if (update.isNotEmpty) {
        final index = _tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) {
          _tasks[index] = _tasks[index].copyWith(
            title: update['title'] ?? _tasks[index].title,
            description: update['description'] ?? _tasks[index].description,
            isCompleted: update['isCompleted'] ?? _tasks[index].isCompleted,
          );
          notifyListeners();
        }
      }
    });
  }

  Future<void> createTask(Task task) async {
    try {
      await _taskService.createTask(task);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}