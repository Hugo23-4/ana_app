import '../entities/task.dart';
import '../repositories/task_repository.dart';

class ToggleTaskCompletedUseCase {
  final TaskRepository repository;

  ToggleTaskCompletedUseCase(this.repository);

  Future<void> call(Task task) {
    return repository.toggleTaskCompleted(task);
  }
}
