import '../entities/automation_rule.dart';
import '../../../calendar/domain/entities/event.dart';

class AutomationEvaluationResult {
  final AutomationRule rule;
  final String proposalMessage;
  final String actionRoute;

  const AutomationEvaluationResult({
    required this.rule,
    required this.proposalMessage,
    required this.actionRoute,
  });
}

class EvaluateAutomationsUseCase {
  List<AutomationEvaluationResult> call({
    required List<AutomationRule> rules,
    required DateTime now,
    required List<Event> calendarEvents,
    int focusMinutesToday = 0,
  }) {
    final List<AutomationEvaluationResult> proposals = [];

    final activeRules = rules.where((r) => r.isEnabled).toList();

    for (final rule in activeRules) {
      switch (rule.actionType) {
        case AutomationActionType.weeklyReview:
          // Domingo a partir de las 20:00 (§25)
          if (now.weekday == DateTime.sunday && now.hour >= 20) {
            proposals.add(AutomationEvaluationResult(
              rule: rule,
              proposalMessage: 'Domingo 20:00: Es hora de tu resumen semanal y análisis de tareas estancadas.',
              actionRoute: '/revision-semanal',
            ));
          }
          break;

        case AutomationActionType.createPrepReminder:
          // Víspera de reuniones mañana (§25: "Si tengo una reunión mañana, recuérdame preparar el material")
          final tomorrow = now.add(const Duration(days: 1));
          final meetingTomorrow = calendarEvents.any((e) {
            final isTomorrow = e.date.year == tomorrow.year &&
                e.date.month == tomorrow.month &&
                e.date.day == tomorrow.day;
            final isMeeting = e.title.toLowerCase().contains('reuni') ||
                e.title.toLowerCase().contains('meeting') ||
                e.title.toLowerCase().contains('entrevista') ||
                e.title.toLowerCase().contains('presentaci');
            return isTomorrow && isMeeting;
          });

          if (meetingTomorrow) {
            proposals.add(AutomationEvaluationResult(
              rule: rule,
              proposalMessage: 'Mañana tienes una reunión programada en el calendario. ¿Quieres que preparemos un recordatorio para el material?',
              actionRoute: '/crear-recordatorio',
            ));
          }
          break;

        case AutomationActionType.suggestRestBreak:
          // Pausa tras 50 min de Focus (§18)
          if (focusMinutesToday >= 50) {
            proposals.add(AutomationEvaluationResult(
              rule: rule,
              proposalMessage: 'Has acumulado $focusMinutesToday min de concentración. Ana te propone un descanso reparador de 20 min.',
              actionRoute: '/plan-my-day',
            ));
          }
          break;

        case AutomationActionType.dailyBriefing:
          // Briefing matutino interactivo
          if (now.hour >= 8 && now.hour < 12) {
            proposals.add(AutomationEvaluationResult(
              rule: rule,
              proposalMessage: 'Buenos días: Tu briefing y agenda de hoy están listos.',
              actionRoute: '/home',
            ));
          }
          break;

        case AutomationActionType.proposeFinanceExpense:
          // Ejecutado en tiempo real en compras
          break;
      }
    }

    return proposals;
  }
}
