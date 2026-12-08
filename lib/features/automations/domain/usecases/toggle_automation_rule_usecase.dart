import '../repositories/automation_repository.dart';

class ToggleAutomationRuleUseCase {
  final AutomationRepository repository;

  ToggleAutomationRuleUseCase(this.repository);

  Future<void> call(String ruleId, bool isEnabled) {
    return repository.toggleRule(ruleId, isEnabled);
  }
}
