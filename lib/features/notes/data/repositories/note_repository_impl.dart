import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest_user';

  CollectionReference<Map<String, dynamic>> get _notesRef =>
      _db.collection('notes');

  @override
  Stream<List<Note>> getNotes() {
    if (_userId.isEmpty) return Stream.value([]);
    return _notesRef
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => NoteModel.fromFirestore(doc)).toList());
  }

  @override
  Future<void> addTextNote(String content) async {
    if (_userId.isEmpty) return;
    final note = NoteModel(
      id: '',
      content: content,
      createdAt: DateTime.now(),
      type: 'text',
    );
    await _notesRef.add(note.toMap(_userId));
  }

  @override
  Future<void> addDrawNote(Uint8List imageBytes) async {
    if (_userId.isEmpty) return;
    String imageUrl = '';
    if (_auth.currentUser == null) {
      final base64String = base64Encode(imageBytes);
      imageUrl = 'data:image/png;base64,$base64String';
    } else {
      try {
        final fileName = 'draw_${DateTime.now().millisecondsSinceEpoch}.png';
        final storageRef =
            _storage.ref().child('users').child(_userId).child('notes').child(fileName);
        await storageRef.putData(imageBytes).timeout(const Duration(seconds: 3));
        imageUrl = await storageRef.getDownloadURL().timeout(const Duration(seconds: 3));
      } catch (_) {
        final base64String = base64Encode(imageBytes);
        imageUrl = 'data:image/png;base64,$base64String';
      }
    }

    final note = NoteModel(
      id: '',
      content: '',
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
      type: 'draw',
    );
    await _notesRef.add(note.toMap(_userId));
  }

  @override
  Future<void> deleteNote(String id) async {
    await _notesRef.doc(id).delete();
  }
}
