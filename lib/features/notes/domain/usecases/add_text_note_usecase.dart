import '../repositories/note_repository.dart';

class AddTextNoteUseCase {
  final NoteRepository repository;

  AddTextNoteUseCase(this.repository);

  Future<void> call(String content) {
    return repository.addTextNote(content);
  }
}
