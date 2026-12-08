import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest_user';

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _db.collection('tasks');

  @override
  Stream<List<Task>> getTasks() {
    if (_userId.isEmpty) return Stream.value([]);
    return _tasksRef
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList());
  }

  @override
  Future<List<Task>> getTasksOnce() async {
    if (_userId.isEmpty) return [];
    final snapshot = await _tasksRef
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> addTask(String title, String description) async {
    if (_userId.isEmpty) return;
    final task = TaskModel(
      id: '',
      title: title,
      description: description,
      completed: false,
      createdAt: DateTime.now(),
    );
    await _tasksRef.add(task.toMap(_userId));
  }

  @override
  Future<void> updateTask(Task task) async {
    await _tasksRef.doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'completed': task.completed,
    });
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }

  @override
  Future<void> toggleTaskCompleted(Task task) async {
    await _tasksRef.doc(task.id).update({
      'completed': !task.completed,
    });
  }
}
