import '../entities/project.dart';
import '../repositories/project_repository.dart';

class AddProjectUseCase {
  final ProjectRepository repository;

  AddProjectUseCase(this.repository);

  Future<void> call(Project project) {
    return repository.addProject(project);
  }
}
