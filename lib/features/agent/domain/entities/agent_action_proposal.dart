import 'package:flutter/foundation.dart';

/// Tipo de acción orquestada por el modo agente (§26 del Roadmap).
enum AgentActionType {
  rescheduleTask,
  resolveEventConflict,
  clusterTasksByProject,
  insertRestBreak,
  balanceDailyWorkload,
}

/// Propuesta individual de acción generada por el agente autónomo.
@immutable
class AgentActionProposal {
  final String id;
  final AgentActionType type;
  final String title;
  final String rationale; // Motivo transparente de por qué Ana propone el cambio
  final String? relatedProjectId;
  final String? relatedProjectTitle;
  final DateTime targetDate;
  final String? originalSlot;
  final String proposedSlot;
  final bool isApproved;

  const AgentActionProposal({
    required this.id,
    required this.type,
    required this.title,
    required this.rationale,
    this.relatedProjectId,
    this.relatedProjectTitle,
    required this.targetDate,
    this.originalSlot,
    required this.proposedSlot,
    this.isApproved = true,
  });

  AgentActionProposal copyWith({
    String? id,
    AgentActionType? type,
    String? title,
    String? rationale,
    String? relatedProjectId,
    String? relatedProjectTitle,
    DateTime? targetDate,
    String? originalSlot,
    String? proposedSlot,
    bool? isApproved,
  }) {
    return AgentActionProposal(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      rationale: rationale ?? this.rationale,
      relatedProjectId: relatedProjectId ?? this.relatedProjectId,
      relatedProjectTitle: relatedProjectTitle ?? this.relatedProjectTitle,
      targetDate: targetDate ?? this.targetDate,
      originalSlot: originalSlot ?? this.originalSlot,
      proposedSlot: proposedSlot ?? this.proposedSlot,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  String get typeLabel {
    switch (type) {
      case AgentActionType.rescheduleTask:
        return 'Reubicar Tarea';
      case AgentActionType.resolveEventConflict:
        return 'Conflicto de Horario';
      case AgentActionType.clusterTasksByProject:
        return 'Agrupar por Proyecto';
      case AgentActionType.insertRestBreak:
        return 'Pausa Reparadora';
      case AgentActionType.balanceDailyWorkload:
        return 'Equilibrar Carga';
    }
  }
}

/// Plan global semanal generado por el modo agente tras analizar calendario, tareas y proyectos.
@immutable
class WeeklyAgentPlan {
  final String id;
  final DateTime generatedAt;
  final String overview;
  final int conflictsDetected;
  final int tasksRebalanced;
  final List<AgentActionProposal> proposals;
  final bool isExecuted;

  const WeeklyAgentPlan({
    required this.id,
    required this.generatedAt,
    required this.overview,
    required this.conflictsDetected,
    required this.tasksRebalanced,
    required this.proposals,
    this.isExecuted = false,
  });

  WeeklyAgentPlan copyWith({
    String? id,
    DateTime? generatedAt,
    String? overview,
    int? conflictsDetected,
    int? tasksRebalanced,
    List<AgentActionProposal>? proposals,
    bool? isExecuted,
  }) {
    return WeeklyAgentPlan(
      id: id ?? this.id,
      generatedAt: generatedAt ?? this.generatedAt,
      overview: overview ?? this.overview,
      conflictsDetected: conflictsDetected ?? this.conflictsDetected,
      tasksRebalanced: tasksRebalanced ?? this.tasksRebalanced,
      proposals: proposals ?? this.proposals,
      isExecuted: isExecuted ?? this.isExecuted,
    );
  }

  int get approvedCount => proposals.where((p) => p.isApproved).length;
}
