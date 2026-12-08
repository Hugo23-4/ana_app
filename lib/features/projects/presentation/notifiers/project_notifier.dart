import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/project.dart';
import '../../domain/usecases/get_projects_usecase.dart';
import '../../domain/usecases/add_project_usecase.dart';
import '../../domain/usecases/update_project_usecase.dart';
import '../../domain/usecases/delete_project_usecase.dart';
import '../../domain/usecases/link_item_to_project_usecase.dart';

class ProjectNotifier extends ChangeNotifier {
  final GetProjectsUseCase getProjectsUseCase;
  final AddProjectUseCase addProjectUseCase;
  final UpdateProjectUseCase updateProjectUseCase;
  final DeleteProjectUseCase deleteProjectUseCase;
  final LinkItemToProjectUseCase linkItemToProjectUseCase;

  List<Project> _projects = [];
  bool _isLoading = true;
  StreamSubscription<List<Project>>? _subscription;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;

  ProjectNotifier({
    required this.getProjectsUseCase,
    required this.addProjectUseCase,
    required this.updateProjectUseCase,
    required this.deleteProjectUseCase,
    required this.linkItemToProjectUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getProjectsUseCase().listen((list) {
      _projects = list;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addProject({
    required String title,
    String description = '',
    String iconEmoji = '📁',
    String colorHex = '#3F51B5',
  }) async {
    final project = Project(
      id: '',
      userId: '',
      title: title,
      description: description,
      iconEmoji: iconEmoji,
      colorHex: colorHex,
      createdAt: DateTime.now(),
    );
    await addProjectUseCase(project);
  }

  Future<void> updateProject(Project project) async {
    await updateProjectUseCase(project);
  }

  Future<void> deleteProject(String id) async {
    await deleteProjectUseCase(id);
  }

  Future<void> linkItem({
    required String projectId,
    required String itemType,
    required String itemId,
  }) async {
    await linkItemToProjectUseCase.link(
      projectId: projectId,
      itemType: itemType,
      itemId: itemId,
    );
  }

  Future<void> unlinkItem({
    required String projectId,
    required String itemType,
    required String itemId,
  }) async {
    await linkItemToProjectUseCase.unlink(
      projectId: projectId,
      itemType: itemType,
      itemId: itemId,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
