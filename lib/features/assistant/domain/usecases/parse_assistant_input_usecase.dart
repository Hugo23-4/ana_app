import '../entities/action_proposal.dart';
import '../repositories/assistant_repository.dart';

class ParseAssistantInputUseCase {
  final AssistantRepository repository;

  ParseAssistantInputUseCase(this.repository);

  Future<List<ActionProposal>> call(String input) {
    return repository.parseInput(input);
  }
}
