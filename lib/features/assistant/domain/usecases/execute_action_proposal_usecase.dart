import '../entities/action_proposal.dart';
import '../repositories/assistant_repository.dart';

class ExecuteActionProposalUseCase {
  final AssistantRepository repository;

  ExecuteActionProposalUseCase(this.repository);

  Future<bool> call(ActionProposal proposal) {
    return repository.executeProposal(proposal);
  }
}
