import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/real_time_service.dart';

class TaskDetailViewModel extends ChangeNotifier {
  final TaskService _taskService;
  final RealTimeService _realTimeService;

  Task? _task;
  bool _isLoading = false;
  String? _error;
  bool _isSharingTask = false;

  TaskDetailViewModel(this._taskService, this._realTimeService);

  Task? get task => _task;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSharingTask => _isSharingTask;

  void setTask(Task task) {
    _task = task;
    notifyListeners();


    _realTimeService.watchTaskUpdates(task.id).listen((update) {
      if (update.isNotEmpty && _task != null) {
        _task = _task!.copyWith(
          title: update['title'] ?? _task!.title,
          description: update['description'] ?? _task!.description,
          isCompleted: update['isCompleted'] ?? _task!.isCompleted,
        );
        notifyListeners();
      }
    });
  }

  Future<void> updateTask({
    String? title,
    String? description,
    bool? isCompleted,
  }) async {
    if (_task == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedTask = _task!.copyWith(
        title: title,
        description: description,
        isCompleted: isCompleted,
        updatedAt: DateTime.now(),
      );


      await _taskService.updateTask(updatedTask);


      await _realTimeService.sendTaskUpdate(_task!.id, {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (isCompleted != null) 'isCompleted': isCompleted,
      });

      _task = updatedTask;
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> shareTask(String email) async {
    if (_task == null) return;

    try {
      _isSharingTask = true;
      notifyListeners();

      await _taskService.shareTask(_task!.id, email);

      _isSharingTask = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isSharingTask = false;
      _error = e.toString();
      notifyListeners();
    }
  }
}