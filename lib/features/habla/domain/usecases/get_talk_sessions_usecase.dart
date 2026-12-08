import '../entities/talk_session.dart';
import '../repositories/habla_repository.dart';

class GetTalkSessionsUseCase {
  final HablaRepository repository;

  GetTalkSessionsUseCase(this.repository);

  Stream<List<TalkSession>> call() {
    return repository.getTalkSessions();
  }
}
