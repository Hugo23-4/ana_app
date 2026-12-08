import 'package:ana_app/features/tasks/domain/entities/task.dart';

class WeeklySummary {
  final DateTime startDate;
  final DateTime endDate;
  final int completedTasksCount;
  final int pendingTasksCount;
  final int purchasedItemsCount;
  final double totalExpenses;
  final int activeProjectsCount;
  final int focusMinutes;
  final List<Task> stagnantTasks; // Tareas pendientes con >= 7 o 14 días

  const WeeklySummary({
    required this.startDate,
    required this.endDate,
    this.completedTasksCount = 0,
    this.pendingTasksCount = 0,
    this.purchasedItemsCount = 0,
    this.totalExpenses = 0.0,
    this.activeProjectsCount = 0,
    this.focusMinutes = 0,
    this.stagnantTasks = const [],
  });

  WeeklySummary copyWith({
    DateTime? startDate,
    DateTime? endDate,
    int? completedTasksCount,
    int? pendingTasksCount,
    int? purchasedItemsCount,
    double? totalExpenses,
    int? activeProjectsCount,
    int? focusMinutes,
    List<Task>? stagnantTasks,
  }) {
    return WeeklySummary(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      pendingTasksCount: pendingTasksCount ?? this.pendingTasksCount,
      purchasedItemsCount: purchasedItemsCount ?? this.purchasedItemsCount,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      activeProjectsCount: activeProjectsCount ?? this.activeProjectsCount,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      stagnantTasks: stagnantTasks ?? this.stagnantTasks,
    );
  }
}
