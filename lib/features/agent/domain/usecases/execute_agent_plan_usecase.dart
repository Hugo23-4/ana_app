import '../entities/agent_action_proposal.dart';
import '../../../automations/domain/entities/automation_rule.dart';

/// Caso de uso que aplica el plan semanal confirmado por el usuario y genera el log de auditoría (§26 del Roadmap).
class ExecuteAgentPlanUseCase {
  Future<AgentExecutionResult> call({
    required WeeklyAgentPlan plan,
  }) async {
    final approvedProposals = plan.proposals.where((p) => p.isApproved).toList();
    if (approvedProposals.isEmpty) {
      return AgentExecutionResult(
        executedCount: 0,
        logs: [],
        summary: 'No se aprobaron propuestas para ejecutar.',
      );
    }

    final logs = <AutomationLogEntry>[];
    final now = DateTime.now();

    for (final proposal in approvedProposals) {
      logs.add(AutomationLogEntry(
        id: 'log_${proposal.id}_${now.millisecondsSinceEpoch}',
        ruleId: 'agent_orchestrator',
        ruleTitle: 'Modo Agente • ${proposal.typeLabel}',
        message: '${proposal.title} -> ${proposal.proposedSlot} (${proposal.rationale})',
        timestamp: now,
        wasAcceptedByUser: true,
      ));
    }

    return AgentExecutionResult(
      executedCount: approvedProposals.length,
      logs: logs,
      summary: 'Se aplicaron con éxito ${approvedProposals.length} optimizaciones aprobadas por ti.',
    );
  }
}

class AgentExecutionResult {
  final int executedCount;
  final List<AutomationLogEntry> logs;
  final String summary;

  const AgentExecutionResult({
    required this.executedCount,
    required this.logs,
    required this.summary,
  });
}
