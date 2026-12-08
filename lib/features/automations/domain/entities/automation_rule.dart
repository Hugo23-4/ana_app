/// Tipo de disparador para una regla de automatización (§25 del Roadmap).
enum AutomationTriggerType {
  scheduledTime, // e.g. "Todos los domingos a las 20:00"
  eventBefore,    // e.g. "Si tengo una reunión mañana..."
  focusAccumulated, // e.g. "Tras 50 min de Focus..."
  taskStagnant,   // e.g. "Si una tarea lleva > 7 días..."
  shoppingBought, // e.g. "Al marcar un artículo con precio..."
}

/// Acción propuesta o ejecutada por la automatización.
enum AutomationActionType {
  weeklyReview,
  dailyBriefing,
  createPrepReminder,
  suggestRestBreak,
  proposeFinanceExpense,
}

/// Entidad que representa una regla de automatización visible y revocable.
class AutomationRule {
  final String id;
  final String title;
  final String description;
  final AutomationTriggerType triggerType;
  final AutomationActionType actionType;
  final bool isEnabled;
  final bool requiresConfirmation; // Toda acción propone antes de ejecutar
  final String triggerCondition; // e.g. "Domingos a las 20:00"
  final DateTime? lastTriggeredAt;
  final DateTime createdAt;

  const AutomationRule({
    required this.id,
    required this.title,
    required this.description,
    required this.triggerType,
    required this.actionType,
    this.isEnabled = true,
    this.requiresConfirmation = true,
    required this.triggerCondition,
    this.lastTriggeredAt,
    required this.createdAt,
  });

  AutomationRule copyWith({
    String? id,
    String? title,
    String? description,
    AutomationTriggerType? triggerType,
    AutomationActionType? actionType,
    bool? isEnabled,
    bool? requiresConfirmation,
    String? triggerCondition,
    DateTime? lastTriggeredAt,
    DateTime? createdAt,
  }) {
    return AutomationRule(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      triggerType: triggerType ?? this.triggerType,
      actionType: actionType ?? this.actionType,
      isEnabled: isEnabled ?? this.isEnabled,
      requiresConfirmation: requiresConfirmation ?? this.requiresConfirmation,
      triggerCondition: triggerCondition ?? this.triggerCondition,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Registro de ejecución auditable para el log de automatizaciones.
class AutomationLogEntry {
  final String id;
  final String ruleId;
  final String ruleTitle;
  final String message;
  final DateTime timestamp;
  final bool wasAcceptedByUser;

  const AutomationLogEntry({
    required this.id,
    required this.ruleId,
    required this.ruleTitle,
    required this.message,
    required this.timestamp,
    this.wasAcceptedByUser = true,
  });
}
