import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/projects/domain/entities/project.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/notes/domain/entities/note.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';
import 'package:ana_app/core/services/context_engine.dart';

void main() {
  group('ContextEngine & ProjectBundle Tests', () {
    late Project testProject;
    late List<Task> tasks;
    late List<Note> notes;
    late List<Event> events;
    late List<ShoppingItem> shoppingItems;
    late List<FinanceEntry> financeEntries;

    setUp(() {
      testProject = Project(
        id: 'proj_1',
        userId: 'user_1',
        title: 'Viaje a Roma',
        description: 'Vacaciones de verano',
        iconEmoji: '✈️',
        taskIds: const ['task_1', 'task_2'],
        noteIds: const ['note_1'],
        eventIds: const ['event_1'],
        shoppingItemIds: const ['shop_1'],
        financeEntryIds: const ['fin_1'],
        createdAt: DateTime.now(),
      );

      tasks = [
        Task(
          id: 'task_1',
          title: 'Renovar pasaporte',
          description: '',
          completed: true,
          createdAt: DateTime.now(),
        ),
        Task(
          id: 'task_2',
          title: 'Reservar hotel',
          description: '',
          completed: false,
          createdAt: DateTime.now(),
        ),
        Task(
          id: 'task_3',
          title: 'Comprar comida perro',
          description: '',
          completed: false,
          createdAt: DateTime.now(),
        ),
      ];

      notes = [
        Note(
          id: 'note_1',
          content: 'Lugares para visitar en el viaje a Roma: Coliseo, Vaticano',
          createdAt: DateTime.now(),
        ),
      ];

      events = [
        Event(
          id: 'event_1',
          title: 'Vuelo a Roma',
          description: 'Aeropuerto Barajas',
          date: DateTime.now().add(const Duration(days: 10)),
          createdAt: DateTime.now(),
        ),
      ];

      shoppingItems = [
        ShoppingItem(
          id: 'shop_1',
          name: 'Guía de Roma',
          quantity: 1,
          isBought: false,
        ),
      ];

      financeEntries = [
        FinanceEntry(
          id: 'fin_1',
          userId: 'user_1',
          type: 'gasto',
          category: 'Transporte',
          amount: 145.50,
          description: 'Billetes viaje a Roma',
          date: DateTime.now(),
          createdAt: DateTime.now(),
        ),
      ];
    });

    test('assembleProjectBundle correctly links items by ID and contextual keywords', () {
      final bundle = ContextEngine.assembleProjectBundle(
        project: testProject,
        allTasks: tasks,
        allNotes: notes,
        allEvents: events,
        allShopping: shoppingItems,
        allFinances: financeEntries,
      );

      expect(bundle.tasks.length, 2);
      expect(bundle.completedTasksCount, 1);
      expect(bundle.pendingTasksCount, 1);
      expect(bundle.taskProgress, 0.5);

      expect(bundle.notes.length, 1);
      expect(bundle.events.length, 1);
      expect(bundle.shoppingItems.length, 1);
      expect(bundle.financeEntries.length, 1);
      expect(bundle.totalSpent, 145.50);
    });

    test('queryContext answers natural language question for existing project', () {
      final snapshot = ContextEngine.queryContext(
        query: '¿Cómo va el viaje a Roma?',
        projects: [testProject],
        tasks: tasks,
        notes: notes,
        events: events,
        shoppingItems: shoppingItems,
        financeEntries: financeEntries,
      );

      expect(snapshot.matchedProject, isNotNull);
      expect(snapshot.matchedProject!.title, 'Viaje a Roma');
      expect(snapshot.naturalLanguageSummary, contains('Viaje a Roma'));
      expect(snapshot.naturalLanguageSummary, contains('1 de 2 tareas completadas'));
      expect(snapshot.naturalLanguageSummary, contains('145.50 €'));
    });

    test('queryContext handles general search when no project matches', () {
      final snapshot = ContextEngine.queryContext(
        query: 'comida perro',
        projects: [testProject],
        tasks: tasks,
        notes: notes,
        events: events,
        shoppingItems: shoppingItems,
        financeEntries: financeEntries,
      );

      expect(snapshot.matchedProject, isNull);
      expect(snapshot.relatedTasks.length, 1);
      expect(snapshot.relatedTasks.first.title, 'Comprar comida perro');
      expect(snapshot.naturalLanguageSummary, contains('1 tarea(s) relacionada(s)'));
    });
  });
}
