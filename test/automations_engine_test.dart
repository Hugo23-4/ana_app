import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ana_app/features/automations/domain/entities/automation_rule.dart';
import 'package:ana_app/features/automations/domain/repositories/automation_repository.dart';
import 'package:ana_app/features/automations/data/repositories/automation_repository_impl.dart';
import 'package:ana_app/features/automations/domain/usecases/evaluate_automations_usecase.dart';
import 'package:ana_app/features/automations/presentation/notifiers/automation_notifier.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';

class MockAutomationRepository implements AutomationRepository {
  final List<AutomationRule> _rules = List.from(AutomationRepositoryImpl.defaultRules);
  final List<AutomationLogEntry> _logs = [];

  final _rulesController = StreamController<List<AutomationRule>>.broadcast();
  final _logsController = StreamController<List<AutomationLogEntry>>.broadcast();

  @override
  Stream<List<AutomationRule>> getRules() async* {
    yield List.unmodifiable(_rules);
    yield* _rulesController.stream;
  }

  @override
  Future<void> saveRule(AutomationRule rule) async {
    final idx = _rules.indexWhere((r) => r.id == rule.id);
    if (idx >= 0) {
      _rules[idx] = rule;
    } else {
      _rules.add(rule);
    }
    _rulesController.add(List.unmodifiable(_rules));
  }

  @override
  Future<void> toggleRule(String ruleId, bool isEnabled) async {
    final idx = _rules.indexWhere((r) => r.id == ruleId);
    if (idx >= 0) {
      _rules[idx] = _rules[idx].copyWith(isEnabled: isEnabled);
      _rulesController.add(List.unmodifiable(_rules));
    }
  }

  @override
  Future<void> deleteRule(String ruleId) async {
    _rules.removeWhere((r) => r.id == ruleId);
    _rulesController.add(List.unmodifiable(_rules));
  }

  @override
  Stream<List<AutomationLogEntry>> getLogs() async* {
    yield List.unmodifiable(_logs);
    yield* _logsController.stream;
  }

  @override
  Future<void> addLogEntry(AutomationLogEntry entry) async {
    _logs.insert(0, entry);
    _logsController.add(List.unmodifiable(_logs));
  }

  @override
  Future<void> clearLogs() async {
    _logs.clear();
    _logsController.add(List.unmodifiable(_logs));
  }

  void dispose() {
    _rulesController.close();
    _logsController.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Automations Engine Tests (Section 25 Proactive Rules & Automations)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('AutomationRepository loads built-in templates correctly', () async {
      final repo = MockAutomationRepository();
      final rules = await repo.getRules().first;

      expect(rules.length, greaterThanOrEqualTo(5));
      expect(rules.any((r) => r.id == 'rule_weekly_review'), isTrue);
      expect(rules.any((r) => r.id == 'rule_meeting_prep'), isTrue);
      expect(rules.any((r) => r.id == 'rule_rest_after_focus'), isTrue);
      expect(rules.any((r) => r.id == 'rule_shopping_finance'), isTrue);
      expect(rules.any((r) => r.id == 'rule_morning_briefing'), isTrue);

      // Verify visibility & revocable principle
      for (final rule in rules) {
        expect(rule.title.isNotEmpty, isTrue);
        expect(rule.description.isNotEmpty, isTrue);
      }
    });

    test('AutomationRepository can toggle rule state and persist custom rules', () async {
      final repo = MockAutomationRepository();
      await repo.toggleRule('rule_weekly_review', false);

      var rules = await repo.getRules().first;
      var targetRule = rules.firstWhere((r) => r.id == 'rule_weekly_review');
      expect(targetRule.isEnabled, isFalse);

      await repo.toggleRule('rule_weekly_review', true);
      rules = await repo.getRules().first;
      targetRule = rules.firstWhere((r) => r.id == 'rule_weekly_review');
      expect(targetRule.isEnabled, isTrue);

      final customRule = AutomationRule(
        id: 'rule_custom_1',
        title: 'Cierre diario 22:00',
        description: 'Revisar notas antes de dormir',
        isEnabled: true,
        triggerType: AutomationTriggerType.scheduledTime,
        triggerCondition: 'Todos los días a las 22:00',
        actionType: AutomationActionType.dailyBriefing,
        createdAt: DateTime.now(),
      );

      await repo.saveRule(customRule);
      rules = await repo.getRules().first;
      expect(rules.any((r) => r.id == 'rule_custom_1'), isTrue);

      await repo.deleteRule('rule_custom_1');
      rules = await repo.getRules().first;
      expect(rules.any((r) => r.id == 'rule_custom_1'), isFalse);
    });

    test('EvaluateAutomationsUseCase triggers Sunday review on Sunday 20:00', () {
      final evaluator = EvaluateAutomationsUseCase();
      final sundayReviewRule = AutomationRule(
        id: 'rule_weekly_review',
        title: 'Revisión Dominical 20:00',
        description: 'Proponer la revisión semanal los domingos a las 20:00.',
        isEnabled: true,
        triggerType: AutomationTriggerType.scheduledTime,
        triggerCondition: 'Domingos a las 20:00',
        actionType: AutomationActionType.weeklyReview,
        createdAt: DateTime.now(),
      );

      // Sunday at 20:05 (within matching time window)
      final sunday2005 = DateTime(2026, 10, 4, 20, 5); // 2026-10-04 is Sunday
      expect(sunday2005.weekday, DateTime.sunday);

      final resultsOnSunday = evaluator.call(
        rules: [sundayReviewRule],
        now: sunday2005,
        calendarEvents: [],
      );

      expect(resultsOnSunday.length, 1);
      expect(resultsOnSunday.first.rule.id, 'rule_weekly_review');
      expect(resultsOnSunday.first.rule.requiresConfirmation, isTrue);
      expect(resultsOnSunday.first.actionRoute, '/revision-semanal');

      // Monday at 10:00 (should NOT trigger)
      final monday1000 = DateTime(2026, 10, 5, 10, 0);
      final resultsOnMonday = evaluator.call(
        rules: [sundayReviewRule],
        now: monday1000,
        calendarEvents: [],
      );

      expect(resultsOnMonday, isEmpty);
    });

    test('EvaluateAutomationsUseCase triggers calendar meeting prep for tomorrow', () {
      final evaluator = EvaluateAutomationsUseCase();
      final meetingRule = AutomationRule(
        id: 'rule_meeting_prep',
        title: 'Preparación de reuniones',
        description: 'Avisar en víspera de reuniones para preparar material.',
        isEnabled: true,
        triggerType: AutomationTriggerType.eventBefore,
        triggerCondition: 'Reunión en el calendario al día siguiente',
        actionType: AutomationActionType.createPrepReminder,
        createdAt: DateTime.now(),
      );

      final now = DateTime(2026, 10, 5, 14, 0);
      final tomorrow = now.add(const Duration(days: 1));
      final upcomingMeeting = Event(
        id: 'event_sync',
        title: 'Reunión de Sincronización',
        description: 'Repasar sprint',
        date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0),
        createdAt: now,
      );

      final results = evaluator.call(
        rules: [meetingRule],
        now: now,
        calendarEvents: [upcomingMeeting],
      );

      expect(results.length, 1);
      expect(results.first.proposalMessage.contains('reunión'), isTrue);
      expect(results.first.rule.requiresConfirmation, isTrue);
      expect(results.first.actionRoute, '/crear-recordatorio');
    });

    test('AutomationNotifier provides active proposals, execution, and audit logging', () async {
      final repo = MockAutomationRepository();
      final notifier = AutomationNotifier(repository: repo);

      // Wait for stream load
      await Future.delayed(const Duration(milliseconds: 50));
      expect(notifier.rules.isNotEmpty, isTrue);

      // Manually trigger evaluation on Sunday evening
      final sundayTime = DateTime(2026, 10, 4, 20, 2);
      notifier.evaluateContext(now: sundayTime, calendarEvents: []);
      expect(notifier.activeProposals.isNotEmpty, isTrue);

      final proposalToExecute = notifier.activeProposals.first;
      await notifier.handleProposalDecision(proposalToExecute, wasAccepted: true);

      // Proposal removed from active list after execution
      expect(notifier.activeProposals.any((p) => p.rule.id == proposalToExecute.rule.id), isFalse);

      // Log entry recorded
      expect(notifier.logs.isNotEmpty, isTrue);
      expect(notifier.logs.first.ruleTitle, proposalToExecute.rule.title);
      expect(notifier.logs.first.wasAcceptedByUser, isTrue);
    });
  });
}
