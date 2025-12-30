import 'package:flutter/foundation.dart';
import '../model/task_model.dart';

/// Controller: Manages the list of tasks and business logic.
/// It uses ChangeNotifier to notify listeners (the View) when data changes.
class TaskController extends ChangeNotifier {
  final List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  void addTask(String title, String description) {
    final newTask = Task(
      id: DateTime.now().toString(),
      title: title,
      description: description,
    );
    _tasks.add(newTask);
    notifyListeners();
  }

  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void toggleTaskStatus(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
      notifyListeners();
    }
  }
}
