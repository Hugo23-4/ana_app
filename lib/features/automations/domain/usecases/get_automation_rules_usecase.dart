import '../entities/automation_rule.dart';
import '../repositories/automation_repository.dart';

class GetAutomationRulesUseCase {
  final AutomationRepository repository;

  GetAutomationRulesUseCase(this.repository);

  Stream<List<AutomationRule>> call() {
    return repository.getRules();
  }
}
