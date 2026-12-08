import 'dart:typed_data';
import '../entities/note.dart';

abstract class NoteRepository {
  Stream<List<Note>> getNotes();
  Future<void> addTextNote(String content);
  Future<void> addDrawNote(Uint8List imageBytes);
  Future<void> deleteNote(String id);
}
