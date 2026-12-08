import '../repositories/project_repository.dart';

class LinkItemToProjectUseCase {
  final ProjectRepository repository;

  LinkItemToProjectUseCase(this.repository);

  Future<void> link({
    required String projectId,
    required String itemType, // 'task', 'note', 'event', 'shopping', 'finance'
    required String itemId,
  }) {
    return repository.linkItemToProject(projectId, itemType, itemId);
  }

  Future<void> unlink({
    required String projectId,
    required String itemType,
    required String itemId,
  }) {
    return repository.unlinkItemFromProject(projectId, itemType, itemId);
  }
}
