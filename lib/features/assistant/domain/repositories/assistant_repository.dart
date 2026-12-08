import '../entities/action_proposal.dart';

abstract class AssistantRepository {
  Future<List<ActionProposal>> parseInput(String input);
  Future<bool> executeProposal(ActionProposal proposal);
}
