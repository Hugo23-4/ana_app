import '../repositories/habla_repository.dart';

class DeleteTalkSessionUseCase {
  final HablaRepository repository;

  DeleteTalkSessionUseCase(this.repository);

  Future<void> call(String sessionId) {
    return repository.deleteTalkSession(sessionId);
  }
}
