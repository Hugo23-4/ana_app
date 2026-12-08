import '../entities/project.dart';

abstract class ProjectRepository {
  Stream<List<Project>> getProjects();
  Future<List<Project>> getProjectsOnce();
  Future<void> addProject(Project project);
  Future<void> updateProject(Project project);
  Future<void> deleteProject(String id);
  Future<void> linkItemToProject(String projectId, String itemType, String itemId);
  Future<void> unlinkItemFromProject(String projectId, String itemType, String itemId);
}
