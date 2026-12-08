import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/automation_rule.dart';
import '../../domain/repositories/automation_repository.dart';
import '../../domain/usecases/get_automation_rules_usecase.dart';
import '../../domain/usecases/toggle_automation_rule_usecase.dart';
import '../../domain/usecases/evaluate_automations_usecase.dart';
import '../../../calendar/domain/entities/event.dart';

class AutomationNotifier extends ChangeNotifier {
  final AutomationRepository _repository;
  final GetAutomationRulesUseCase _getRulesUseCase;
  final ToggleAutomationRuleUseCase _toggleRuleUseCase;
  final EvaluateAutomationsUseCase _evaluateUseCase;

  List<AutomationRule> _rules = [];
  List<AutomationLogEntry> _logs = [];
  List<AutomationEvaluationResult> _activeProposals = [];
  bool _isLoading = true;

  StreamSubscription? _rulesSub;
  StreamSubscription? _logsSub;

  List<AutomationRule> get rules => List.unmodifiable(_rules);
  List<AutomationLogEntry> get logs => List.unmodifiable(_logs);
  List<AutomationEvaluationResult> get activeProposals => List.unmodifiable(_activeProposals);
  bool get isLoading => _isLoading;

  AutomationNotifier({
    required AutomationRepository repository,
    GetAutomationRulesUseCase? getRulesUseCase,
    ToggleAutomationRuleUseCase? toggleRuleUseCase,
    EvaluateAutomationsUseCase? evaluateUseCase,
  })  : _repository = repository,
        _getRulesUseCase = getRulesUseCase ?? GetAutomationRulesUseCase(repository),
        _toggleRuleUseCase = toggleRuleUseCase ?? ToggleAutomationRuleUseCase(repository),
        _evaluateUseCase = evaluateUseCase ?? EvaluateAutomationsUseCase() {
    _subscribe();
  }

  void _subscribe() {
    _rulesSub?.cancel();
    _rulesSub = _getRulesUseCase().listen((rulesList) {
      _rules = rulesList;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });

    _logsSub?.cancel();
    _logsSub = _repository.getLogs().listen((logsList) {
      _logs = logsList;
      notifyListeners();
    });
  }

  Future<void> toggleRule(String ruleId, bool isEnabled) async {
    final idx = _rules.indexWhere((r) => r.id == ruleId);
    if (idx >= 0) {
      _rules[idx] = _rules[idx].copyWith(isEnabled: isEnabled);
      notifyListeners();
    }
    await _toggleRuleUseCase(ruleId, isEnabled);
  }

  Future<void> saveRule(AutomationRule rule) async {
    await _repository.saveRule(rule);
  }

  Future<void> deleteRule(String ruleId) async {
    await _repository.deleteRule(ruleId);
  }

  Future<void> clearLogs() async {
    await _repository.clearLogs();
    _logs = [];
    notifyListeners();
  }

  void evaluateContext({
    required DateTime now,
    required List<Event> calendarEvents,
    int focusMinutesToday = 0,
  }) {
    _activeProposals = _evaluateUseCase(
      rules: _rules,
      now: now,
      calendarEvents: calendarEvents,
      focusMinutesToday: focusMinutesToday,
    );
    notifyListeners();
  }

  Future<void> handleProposalDecision(
    AutomationEvaluationResult proposal, {
    required bool wasAccepted,
  }) async {
    _activeProposals.removeWhere((p) => p.rule.id == proposal.rule.id);
    notifyListeners();

    await _repository.addLogEntry(
      AutomationLogEntry(
        id: '',
        ruleId: proposal.rule.id,
        ruleTitle: proposal.rule.title,
        message: wasAccepted
            ? 'Aceptada por el usuario: ${proposal.proposalMessage}'
            : 'Descartada por el usuario: ${proposal.proposalMessage}',
        timestamp: DateTime.now(),
        wasAcceptedByUser: wasAccepted,
      ),
    );
  }

  @override
  void dispose() {
    _rulesSub?.cancel();
    _logsSub?.cancel();
    super.dispose();
  }
}
