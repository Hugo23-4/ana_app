import 'project.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/notes/domain/entities/note.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';

class ProjectBundle {
  final Project project;
  final List<Task> tasks;
  final List<Note> notes;
  final List<Event> events;
  final List<ShoppingItem> shoppingItems;
  final List<FinanceEntry> financeEntries;

  const ProjectBundle({
    required this.project,
    required this.tasks,
    required this.notes,
    required this.events,
    required this.shoppingItems,
    required this.financeEntries,
  });

  int get completedTasksCount => tasks.where((t) => t.completed).length;
  int get pendingTasksCount => tasks.where((t) => !t.completed).length;

  double get taskProgress {
    if (tasks.isEmpty) return 0.0;
    return (completedTasksCount / tasks.length).clamp(0.0, 1.0);
  }

  double get totalSpent {
    double sum = 0.0;
    for (final f in financeEntries) {
      if (f.type == 'gasto') sum += f.amount;
    }
    return sum;
  }

  int get completedPurchasesCount => shoppingItems.where((s) => s.isBought).length;
  int get pendingPurchasesCount => shoppingItems.where((s) => !s.isBought).length;

  int get totalItemsCount =>
      tasks.length + notes.length + events.length + shoppingItems.length + financeEntries.length;
}
