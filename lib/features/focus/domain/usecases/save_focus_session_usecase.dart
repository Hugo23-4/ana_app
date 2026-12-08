import '../entities/focus_session.dart';
import '../repositories/focus_repository.dart';

class SaveFocusSessionUseCase {
  final FocusRepository repository;

  SaveFocusSessionUseCase(this.repository);

  Future<void> call(FocusSession session) {
    return repository.saveFocusSession(session);
  }
}
