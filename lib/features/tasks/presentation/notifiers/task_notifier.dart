import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/toggle_task_completed_usecase.dart';

class TaskNotifier extends ChangeNotifier {
  final GetTasksUseCase getTasksUseCase;
  final AddTaskUseCase addTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final ToggleTaskCompletedUseCase toggleTaskCompletedUseCase;

  List<Task> _tasks = [];
  bool _isLoading = true;
  StreamSubscription<List<Task>>? _subscription;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  TaskNotifier({
    required this.getTasksUseCase,
    required this.addTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
    required this.toggleTaskCompletedUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getTasksUseCase().listen((taskList) {
      _tasks = taskList;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addTask(String title, String description) async {
    await addTaskUseCase(title, description);
  }

  Future<void> updateTask(Task task) async {
    await updateTaskUseCase(task);
  }

  Future<void> deleteTask(String id) async {
    await deleteTaskUseCase(id);
  }

  Future<void> toggleCompleted(Task task) async {
    await toggleTaskCompletedUseCase(task);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
