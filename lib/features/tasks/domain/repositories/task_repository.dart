import '../entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> getTasks();
  Future<List<Task>> getTasksOnce();
  Future<void> addTask(String title, String description);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> toggleTaskCompleted(Task task);
}
