import '../entities/talk_session.dart';
import '../repositories/habla_repository.dart';

class SaveTalkSessionUseCase {
  final HablaRepository repository;

  SaveTalkSessionUseCase(this.repository);

  Future<void> call(TalkSession session) {
    return repository.saveTalkSession(session);
  }
}
