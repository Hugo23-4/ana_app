import '../entities/project.dart';
import '../repositories/project_repository.dart';

class UpdateProjectUseCase {
  final ProjectRepository repository;

  UpdateProjectUseCase(this.repository);

  Future<void> call(Project project) {
    return repository.updateProject(project);
  }
}
