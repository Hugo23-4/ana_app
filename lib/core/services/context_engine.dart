import 'package:ana_app/features/projects/domain/entities/project.dart';
import 'package:ana_app/features/projects/domain/entities/project_bundle.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/notes/domain/entities/note.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';

class ContextSnapshot {
  final String query;
  final Project? matchedProject;
  final ProjectBundle? projectBundle;
  final List<Task> relatedTasks;
  final List<Event> relatedEvents;
  final List<ShoppingItem> relatedShopping;
  final List<FinanceEntry> relatedFinances;
  final List<Note> relatedNotes;
  final String naturalLanguageSummary;

  const ContextSnapshot({
    required this.query,
    this.matchedProject,
    this.projectBundle,
    this.relatedTasks = const [],
    this.relatedEvents = const [],
    this.relatedShopping = const [],
    this.relatedFinances = const [],
    this.relatedNotes = const [],
    required this.naturalLanguageSummary,
  });
}

class ContextEngine {
  /// Vincula en memoria un proyecto con sus entidades relacionadas
  static ProjectBundle assembleProjectBundle({
    required Project project,
    required List<Task> allTasks,
    required List<Note> allNotes,
    required List<Event> allEvents,
    required List<ShoppingItem> allShopping,
    required List<FinanceEntry> allFinances,
  }) {
    final lowerTitle = project.title.toLowerCase();

    // 1. Relación por ID explícito o por coincidencia temática
    final matchedTasks = allTasks.where((t) {
      if (project.taskIds.contains(t.id)) return true;
      if (lowerTitle.length > 2 && t.title.toLowerCase().contains(lowerTitle)) return true;
      return false;
    }).toList();

    final matchedNotes = allNotes.where((n) {
      if (project.noteIds.contains(n.id)) return true;
      if (lowerTitle.length > 2 && n.content.toLowerCase().contains(lowerTitle)) return true;
      return false;
    }).toList();

    final matchedEvents = allEvents.where((e) {
      if (project.eventIds.contains(e.id)) return true;
      if (lowerTitle.length > 2 && e.title.toLowerCase().contains(lowerTitle)) return true;
      return false;
    }).toList();

    final matchedShopping = allShopping.where((s) {
      if (project.shoppingItemIds.contains(s.id)) return true;
      if (lowerTitle.length > 2 && s.name.toLowerCase().contains(lowerTitle)) return true;
      return false;
    }).toList();

    final matchedFinances = allFinances.where((f) {
      if (project.financeEntryIds.contains(f.id)) return true;
      if (lowerTitle.length > 2 && f.description.toLowerCase().contains(lowerTitle)) return true;
      return false;
    }).toList();

    return ProjectBundle(
      project: project,
      tasks: matchedTasks,
      notes: matchedNotes,
      events: matchedEvents,
      shoppingItems: matchedShopping,
      financeEntries: matchedFinances,
    );
  }

  /// Analiza una consulta contextual en lenguaje natural (ej. "¿Cómo va el viaje?")
  static ContextSnapshot queryContext({
    required String query,
    required List<Project> projects,
    required List<Task> tasks,
    required List<Note> notes,
    required List<Event> events,
    required List<ShoppingItem> shoppingItems,
    required List<FinanceEntry> financeEntries,
  }) {
    final cleanQuery = query.toLowerCase().trim();

    // 1. Buscar si la pregunta apunta a un proyecto concreto
    for (final project in projects) {
      final projectTitle = project.title.toLowerCase();
      if (cleanQuery.contains(projectTitle) || projectTitle.contains(cleanQuery)) {
        final bundle = assembleProjectBundle(
          project: project,
          allTasks: tasks,
          allNotes: notes,
          allEvents: events,
          allShopping: shoppingItems,
          allFinances: financeEntries,
        );

        final summary = _formatProjectSummary(bundle);
        return ContextSnapshot(
          query: query,
          matchedProject: project,
          projectBundle: bundle,
          relatedTasks: bundle.tasks,
          relatedEvents: bundle.events,
          relatedShopping: bundle.shoppingItems,
          relatedFinances: bundle.financeEntries,
          relatedNotes: bundle.notes,
          naturalLanguageSummary: summary,
        );
      }
    }

    // 2. Si no coincide con un proyecto completo, buscar contexto difuso
    final matchingTasks = tasks.where((t) => t.title.toLowerCase().contains(cleanQuery)).toList();
    final matchingEvents = events.where((e) => e.title.toLowerCase().contains(cleanQuery)).toList();
    final matchingShopping = shoppingItems.where((s) => s.name.toLowerCase().contains(cleanQuery)).toList();
    final matchingFinances = financeEntries.where((f) => f.description.toLowerCase().contains(cleanQuery)).toList();
    final matchingNotes = notes.where((n) => n.content.toLowerCase().contains(cleanQuery)).toList();

    final buffer = StringBuffer();
    if (matchingTasks.isNotEmpty) {
      buffer.write('${matchingTasks.length} tarea(s) relacionada(s). ');
    }
    if (matchingEvents.isNotEmpty) {
      buffer.write('${matchingEvents.length} evento(s) relacionado(s). ');
    }
    if (matchingShopping.isNotEmpty) {
      buffer.write('${matchingShopping.length} ítem(s) de compra. ');
    }
    if (matchingFinances.isNotEmpty) {
      buffer.write('${matchingFinances.length} movimiento(s) financiero(s). ');
    }

    final summary = buffer.isEmpty
        ? 'No he encontrado ningún proyecto ni elemento relacionado con "$query".'
        : 'He encontrado: ${buffer.toString()}';

    return ContextSnapshot(
      query: query,
      relatedTasks: matchingTasks,
      relatedEvents: matchingEvents,
      relatedShopping: matchingShopping,
      relatedFinances: matchingFinances,
      relatedNotes: matchingNotes,
      naturalLanguageSummary: summary,
    );
  }

  static String _formatProjectSummary(ProjectBundle bundle) {
    final p = bundle.project;
    final buffer = StringBuffer('En el proyecto "${p.title}": ');

    if (bundle.tasks.isNotEmpty) {
      buffer.write('${bundle.completedTasksCount} de ${bundle.tasks.length} tareas completadas (${(bundle.taskProgress * 100).toInt()}%). ');
    } else {
      buffer.write('Sin tareas pendientes. ');
    }

    if (bundle.events.isNotEmpty) {
      buffer.write('${bundle.events.length} evento(s) agendado(s). ');
    }

    if (bundle.totalSpent > 0) {
      buffer.write('Gasto acumulado: ${bundle.totalSpent.toStringAsFixed(2)} €. ');
    }

    if (bundle.pendingPurchasesCount > 0) {
      buffer.write('${bundle.pendingPurchasesCount} compra(s) pendiente(s). ');
    }

    return buffer.toString().trim();
  }
}
