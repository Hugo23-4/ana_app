import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/get_notes_usecase.dart';
import '../../domain/usecases/add_text_note_usecase.dart';
import '../../domain/usecases/add_draw_note_usecase.dart';
import '../../domain/usecases/delete_note_usecase.dart';

class NotesNotifier extends ChangeNotifier {
  final GetNotesUseCase getNotesUseCase;
  final AddTextNoteUseCase addTextNoteUseCase;
  final AddDrawNoteUseCase addDrawNoteUseCase;
  final DeleteNoteUseCase deleteNoteUseCase;

  List<Note> _notes = [];
  bool _isLoading = true;
  StreamSubscription<List<Note>>? _subscription;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;

  NotesNotifier({
    required this.getNotesUseCase,
    required this.addTextNoteUseCase,
    required this.addDrawNoteUseCase,
    required this.deleteNoteUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getNotesUseCase().listen((noteList) {
      _notes = noteList;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addTextNote(String content) async {
    await addTextNoteUseCase(content);
  }

  Future<void> addDrawNote(Uint8List imageBytes) async {
    await addDrawNoteUseCase(imageBytes);
  }

  Future<void> deleteNote(String id) async {
    await deleteNoteUseCase(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
