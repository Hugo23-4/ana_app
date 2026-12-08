import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/projects/domain/entities/project.dart';
import 'package:ana_app/features/focus/domain/entities/focus_session.dart';
import '../entities/weekly_summary.dart';

class GenerateWeeklyReviewUseCase {
  WeeklySummary call({
    required List<Task> tasks,
    required List<FinanceEntry> financeEntries,
    required List<ShoppingItem> shoppingItems,
    required List<Project> projects,
    required List<FocusSession> focusSessions,
    DateTime? referenceDate,
    int stagnantThresholdDays = 7,
  }) {
    final now = referenceDate ?? DateTime.now();
    // Inicio de la semana (Lunes a las 00:00)
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    // 1. Tareas
    final completedTasks = tasks.where((t) => t.completed).length;
    final pendingTasks = tasks.where((t) => !t.completed).length;

    // 2. Compras
    final purchasedItems = shoppingItems.where((i) {
      return i.isBought &&
          i.createdAt.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          i.createdAt.isBefore(weekEnd);
    }).length;

    // 3. Gastos financieros de la semana
    double totalExpenses = 0.0;
    for (final f in financeEntries) {
      if (f.type == 'gasto' &&
          f.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          f.date.isBefore(weekEnd)) {
        totalExpenses += f.amount;
      }
    }

    // 4. Proyectos activos
    final activeProjects = projects.where((p) => !p.isArchived).length;

    // 5. Minutos de Focus
    int focusMin = 0;
    for (final s in focusSessions) {
      if (s.type == 'focus' &&
          s.completedAt.isAfter(weekStart) &&
          s.completedAt.isBefore(weekEnd)) {
        focusMin += s.durationMinutes;
      }
    }

    // 6. Detección respetuosa de tareas estancadas (>= stagnantThresholdDays)
    final stagnant = tasks.where((t) {
      if (t.completed) return false;
      final daysOld = now.difference(t.createdAt).inDays;
      return daysOld >= stagnantThresholdDays;
    }).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt)); // Las más antiguas primero

    return WeeklySummary(
      startDate: weekStart,
      endDate: weekEnd.subtract(const Duration(seconds: 1)),
      completedTasksCount: completedTasks,
      pendingTasksCount: pendingTasks,
      purchasedItemsCount: purchasedItems > 0 ? purchasedItems : shoppingItems.where((i) => i.isBought).length,
      totalExpenses: totalExpenses,
      activeProjectsCount: activeProjects,
      focusMinutes: focusMin,
      stagnantTasks: stagnant,
    );
  }
}
