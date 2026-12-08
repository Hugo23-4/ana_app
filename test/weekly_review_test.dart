import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/projects/domain/entities/project.dart';
import 'package:ana_app/features/focus/domain/entities/focus_session.dart';
import 'package:ana_app/features/weekly_review/domain/usecases/generate_weekly_review_usecase.dart';

void main() {
  group('Weekly Review & Stagnant Tasks Tests', () {
    late GenerateWeeklyReviewUseCase useCase;
    final now = DateTime(2026, 9, 30, 12, 0); // Miércoles

    setUp(() {
      useCase = GenerateWeeklyReviewUseCase();
    });

    test('Computes weekly tasks, expenses, and focus accurately', () {
      final tasks = [
        Task(id: '1', title: 'Completada 1', description: '', completed: true, createdAt: now),
        Task(id: '2', title: 'Completada 2', description: '', completed: true, createdAt: now),
        Task(id: '3', title: 'Pendiente 1', description: '', completed: false, createdAt: now),
      ];

      final finances = [
        FinanceEntry(
          id: 'f1',
          userId: 'u1',
          type: 'gasto',
          category: 'Comida',
          amount: 45.0,
          description: 'Cena',
          date: now,
          createdAt: now,
        ),
        FinanceEntry(
          id: 'f2',
          userId: 'u1',
          type: 'ingreso',
          category: 'Nómina',
          amount: 2000.0,
          description: 'Sueldo',
          date: now,
          createdAt: now,
        ),
        FinanceEntry(
          id: 'f3',
          userId: 'u1',
          type: 'gasto',
          category: 'Antiguo',
          amount: 150.0,
          description: 'Mes pasado',
          date: now.subtract(const Duration(days: 30)),
          createdAt: now.subtract(const Duration(days: 30)),
        ),
      ];

      final shopping = [
        ShoppingItem(id: 's1', name: 'Manzanas', quantity: 2, isBought: true, createdAt: now),
        ShoppingItem(id: 's2', name: 'Leche', quantity: 1, isBought: false, createdAt: now),
      ];

      final projects = [
        Project(id: 'p1', userId: 'u1', title: 'Viaje Roma', createdAt: now),
        Project(id: 'p2', userId: 'u1', title: 'Archivado', isArchived: true, createdAt: now),
      ];

      final focusSessions = [
        FocusSession(
          id: 'fc1',
          userId: 'u1',
          taskTitle: 'Tesis',
          durationMinutes: 25,
          completedAt: now,
        ),
        FocusSession(
          id: 'fc2',
          userId: 'u1',
          taskTitle: 'Tesis 2',
          durationMinutes: 25,
          completedAt: now,
        ),
      ];

      final summary = useCase.call(
        tasks: tasks,
        financeEntries: finances,
        shoppingItems: shopping,
        projects: projects,
        focusSessions: focusSessions,
        referenceDate: now,
      );

      expect(summary.completedTasksCount, equals(2));
      expect(summary.pendingTasksCount, equals(1));
      expect(summary.totalExpenses, equals(45.0)); // Only the gasto inside the week
      expect(summary.purchasedItemsCount, equals(1));
      expect(summary.activeProjectsCount, equals(1)); // Only non-archived
      expect(summary.focusMinutes, equals(50));
    });

    test('Detects stagnant tasks pending for >= 7 or 14 days and ignores completed tasks', () {
      final stagnantOld = Task(
        id: 't_old',
        title: 'Llevar cámara al taller',
        description: '',
        completed: false,
        createdAt: now.subtract(const Duration(days: 16)), // 16 days ago
      );

      final stagnantWeek = Task(
        id: 't_week',
        title: 'Revisar seguro coche',
        description: '',
        completed: false,
        createdAt: now.subtract(const Duration(days: 8)), // 8 days ago
      );

      final freshTask = Task(
        id: 't_fresh',
        title: 'Comprar pan',
        description: '',
        completed: false,
        createdAt: now.subtract(const Duration(days: 2)), // 2 days ago
      );

      final completedOldTask = Task(
        id: 't_done',
        title: 'Tarea vieja pero hecha',
        description: '',
        completed: true,
        createdAt: now.subtract(const Duration(days: 20)),
      );

      final summary = useCase.call(
        tasks: [stagnantOld, stagnantWeek, freshTask, completedOldTask],
        financeEntries: [],
        shoppingItems: [],
        projects: [],
        focusSessions: [],
        referenceDate: now,
        stagnantThresholdDays: 7,
      );

      expect(summary.stagnantTasks.length, equals(2));
      // Oldest first
      expect(summary.stagnantTasks[0].id, equals('t_old'));
      expect(summary.stagnantTasks[1].id, equals('t_week'));
    });
  });
}
