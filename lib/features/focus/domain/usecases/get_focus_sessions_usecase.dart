import '../entities/focus_session.dart';
import '../repositories/focus_repository.dart';

class GetFocusSessionsUseCase {
  final FocusRepository repository;

  GetFocusSessionsUseCase(this.repository);

  Stream<List<FocusSession>> call() {
    return repository.getFocusSessions();
  }
}
