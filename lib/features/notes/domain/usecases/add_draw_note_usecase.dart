import 'dart:typed_data';
import '../repositories/note_repository.dart';

class AddDrawNoteUseCase {
  final NoteRepository repository;

  AddDrawNoteUseCase(this.repository);

  Future<void> call(Uint8List imageBytes) {
    return repository.addDrawNote(imageBytes);
  }
}
