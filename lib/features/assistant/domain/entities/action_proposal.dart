import 'user_intent.dart';

class ActionProposal {
  final String id;
  final UserIntentType type;
  final String title;
  final String description;
  final DateTime? scheduledDate;
  final double? amount;
  final String? category;
  final int? quantity;
  final String originalSnippet;
  final bool isSelected;

  const ActionProposal({
    required this.id,
    required this.type,
    required this.title,
    this.description = '',
    this.scheduledDate,
    this.amount,
    this.category,
    this.quantity,
    required this.originalSnippet,
    this.isSelected = true,
  });

  ActionProposal copyWith({
    String? id,
    UserIntentType? type,
    String? title,
    String? description,
    DateTime? scheduledDate,
    double? amount,
    String? category,
    int? quantity,
    String? originalSnippet,
    bool? isSelected,
  }) {
    return ActionProposal(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      originalSnippet: originalSnippet ?? this.originalSnippet,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  String get typeLabel {
    switch (type) {
      case UserIntentType.createTask:
        return 'Tarea';
      case UserIntentType.createShoppingItem:
        return 'Compra';
      case UserIntentType.createEvent:
        return 'Evento';
      case UserIntentType.createReminder:
        return 'Recordatorio';
      case UserIntentType.createFinanceEntry:
        return 'Finanzas';
      case UserIntentType.createNote:
        return 'Nota';
      case UserIntentType.search:
        return 'Búsqueda';
      case UserIntentType.dailyBriefing:
        return 'Resumen Diario';
      case UserIntentType.planDay:
        return 'Planificación';
      case UserIntentType.organizeWeek:
        return 'Organizar Semana';
      case UserIntentType.summarize:
        return 'Resumen';
      case UserIntentType.unknown:
        return 'Información';
    }
  }

  String get iconEmoji {
    switch (type) {
      case UserIntentType.createTask:
        return '📋';
      case UserIntentType.createShoppingItem:
        return '🛒';
      case UserIntentType.createEvent:
        return '📅';
      case UserIntentType.createReminder:
        return '🔔';
      case UserIntentType.createFinanceEntry:
        return '💰';
      case UserIntentType.createNote:
        return '📝';
      case UserIntentType.search:
        return '🔍';
      case UserIntentType.dailyBriefing:
        return '☀️';
      case UserIntentType.planDay:
        return '🗺️';
      case UserIntentType.organizeWeek:
        return '🗓️';
      case UserIntentType.summarize:
        return '📊';
      case UserIntentType.unknown:
        return '💡';
    }
  }
}
