import '../repositories/task_repository.dart';

class AddTaskUseCase {
  final TaskRepository repository;

  AddTaskUseCase(this.repository);

  Future<void> call(String title, String description) {
    return repository.addTask(title, description);
  }
}
