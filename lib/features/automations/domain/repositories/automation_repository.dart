import '../entities/automation_rule.dart';

abstract class AutomationRepository {
  Stream<List<AutomationRule>> getRules();
  Future<void> saveRule(AutomationRule rule);
  Future<void> toggleRule(String ruleId, bool isEnabled);
  Future<void> deleteRule(String ruleId);

  Stream<List<AutomationLogEntry>> getLogs();
  Future<void> addLogEntry(AutomationLogEntry entry);
  Future<void> clearLogs();
}
