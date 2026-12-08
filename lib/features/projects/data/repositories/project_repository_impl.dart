import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProjectRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _currentUserId {
    final uid = _auth.currentUser?.uid;
    return (uid != null && uid.isNotEmpty) ? uid : 'guest_user';
  }

  CollectionReference get _projectsCollection => _firestore.collection('projects');

  @override
  Stream<List<Project>> getProjects() {
    if (_currentUserId.isEmpty) {
      return Stream.value([]);
    }

    return _projectsCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ProjectModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<List<Project>> getProjectsOnce() async {
    if (_currentUserId.isEmpty) return [];

    final snapshot = await _projectsCollection
        .where('userId', isEqualTo: _currentUserId)
        .get();

    return snapshot.docs.map((doc) => ProjectModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> addProject(Project project) async {
    if (_currentUserId.isEmpty) return;

    final docRef = _projectsCollection.doc();
    final model = ProjectModel(
      id: docRef.id,
      userId: _currentUserId,
      title: project.title,
      description: project.description,
      iconEmoji: project.iconEmoji,
      colorHex: project.colorHex,
      taskIds: project.taskIds,
      noteIds: project.noteIds,
      eventIds: project.eventIds,
      shoppingItemIds: project.shoppingItemIds,
      financeEntryIds: project.financeEntryIds,
      createdAt: project.createdAt,
      isArchived: project.isArchived,
      status: project.status,
    );

    await docRef.set(model.toFirestore());
  }

  @override
  Future<void> updateProject(Project project) async {
    if (_currentUserId.isEmpty || project.id.isEmpty) return;
    final model = ProjectModel.fromEntity(project);
    await _projectsCollection.doc(project.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteProject(String id) async {
    if (_currentUserId.isEmpty || id.isEmpty) return;
    await _projectsCollection.doc(id).delete();
  }

  @override
  Future<void> linkItemToProject(String projectId, String itemType, String itemId) async {
    if (_currentUserId.isEmpty || projectId.isEmpty || itemId.isEmpty) return;

    String fieldName;
    switch (itemType) {
      case 'task':
        fieldName = 'taskIds';
        break;
      case 'note':
        fieldName = 'noteIds';
        break;
      case 'event':
        fieldName = 'eventIds';
        break;
      case 'shopping':
        fieldName = 'shoppingItemIds';
        break;
      case 'finance':
        fieldName = 'financeEntryIds';
        break;
      default:
        return;
    }

    await _projectsCollection.doc(projectId).update({
      fieldName: FieldValue.arrayUnion([itemId]),
    });
  }

  @override
  Future<void> unlinkItemFromProject(String projectId, String itemType, String itemId) async {
    if (_currentUserId.isEmpty || projectId.isEmpty || itemId.isEmpty) return;

    String fieldName;
    switch (itemType) {
      case 'task':
        fieldName = 'taskIds';
        break;
      case 'note':
        fieldName = 'noteIds';
        break;
      case 'event':
        fieldName = 'eventIds';
        break;
      case 'shopping':
        fieldName = 'shoppingItemIds';
        break;
      case 'finance':
        fieldName = 'financeEntryIds';
        break;
      default:
        return;
    }

    await _projectsCollection.doc(projectId).update({
      fieldName: FieldValue.arrayRemove([itemId]),
    });
  }
}
