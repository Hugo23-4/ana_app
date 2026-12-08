import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/notes/domain/entities/note.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';
import 'package:ana_app/features/reminders/domain/entities/reminder.dart';
import 'package:ana_app/features/projects/domain/entities/project.dart';
import 'package:ana_app/features/projects/presentation/pages/project_detail_page.dart';

class GlobalSearchDelegate extends SearchDelegate<void> {
  final List<Project> projects;
  final List<Task> tasks;
  final List<ShoppingItem> shoppingItems;
  final List<Note> notes;
  final List<Event> events;
  final List<FinanceEntry> financeEntries;
  final List<Reminder> reminders;

  GlobalSearchDelegate({
    this.projects = const [],
    required this.tasks,
    required this.shoppingItems,
    required this.notes,
    required this.events,
    required this.financeEntries,
    required this.reminders,
  }) : super(
          searchFieldLabel: 'Buscar en tareas, notas, proyectos...',
          keyboardType: TextInputType.text,
        );

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Escribe para buscar en todo tu universo Ana',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final q = query.toLowerCase().trim();

    final matchingProjects = projects.where((p) => p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q)).toList();
    final matchingTasks = tasks.where((t) => t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q)).toList();
    final matchingNotes = notes.where((n) => n.content.toLowerCase().contains(q)).toList();
    final matchingEvents = events.where((e) => e.title.toLowerCase().contains(q) || e.description.toLowerCase().contains(q)).toList();
    final matchingShopping = shoppingItems.where((s) => s.name.toLowerCase().contains(q) || s.category.toLowerCase().contains(q)).toList();
    final matchingFinances = financeEntries.where((f) => f.description.toLowerCase().contains(q) || f.category.toLowerCase().contains(q)).toList();
    final matchingReminders = reminders.where((r) => r.title.toLowerCase().contains(q) || r.description.toLowerCase().contains(q)).toList();

    final total = matchingProjects.length + matchingTasks.length + matchingNotes.length + matchingEvents.length + matchingShopping.length + matchingFinances.length + matchingReminders.length;

    if (total == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 54, color: Colors.grey),
            const SizedBox(height: 12),
            Text('No se encontraron resultados para "$query"', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        if (matchingProjects.isNotEmpty) ...[
          _buildSectionHeader('Proyectos (${matchingProjects.length})', Icons.folder, Colors.indigo),
          ...matchingProjects.map((p) => ListTile(
                leading: Text(p.iconEmoji, style: const TextStyle(fontSize: 22)),
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: p.description.isNotEmpty ? Text(p.description) : null,
                onTap: () {
                  close(context, null);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProjectDetailPage(project: p)),
                  );
                },
              )),
          const Divider(),
        ],
        if (matchingTasks.isNotEmpty) ...[
          _buildSectionHeader('Tareas (${matchingTasks.length})', Icons.task, Colors.green),
          ...matchingTasks.map((t) => ListTile(
                leading: Icon(t.completed ? Icons.check_circle : Icons.circle_outlined, color: Colors.green),
                title: Text(t.title, style: TextStyle(decoration: t.completed ? TextDecoration.lineThrough : null)),
                subtitle: t.description.isNotEmpty ? Text(t.description) : null,
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/tareas');
                },
              )),
          const Divider(),
        ],
        if (matchingEvents.isNotEmpty) ...[
          _buildSectionHeader('Eventos (${matchingEvents.length})', Icons.event, Colors.blue),
          ...matchingEvents.map((e) => ListTile(
                leading: const Icon(Icons.event, color: Colors.blue),
                title: Text(e.title),
                subtitle: Text(DateFormat('d MMM yyyy, HH:mm', 'es_ES').format(e.date)),
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/calendario');
                },
              )),
          const Divider(),
        ],
        if (matchingShopping.isNotEmpty) ...[
          _buildSectionHeader('Compras (${matchingShopping.length})', Icons.shopping_bag, Colors.orange),
          ...matchingShopping.map((s) => ListTile(
                leading: Icon(s.isBought ? Icons.check_box : Icons.check_box_outline_blank, color: Colors.orange),
                title: Text(s.name, style: TextStyle(decoration: s.isBought ? TextDecoration.lineThrough : null)),
                subtitle: Text('${s.category} (x${s.quantity})'),
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/compras');
                },
              )),
          const Divider(),
        ],
        if (matchingReminders.isNotEmpty) ...[
          _buildSectionHeader('Recordatorios (${matchingReminders.length})', Icons.notifications, Colors.purple),
          ...matchingReminders.map((r) => ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.purple),
                title: Text(r.title),
                subtitle: Text(DateFormat('d MMM, HH:mm', 'es_ES').format(r.dateTime)),
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/ver-recordatorios');
                },
              )),
          const Divider(),
        ],
        if (matchingNotes.isNotEmpty) ...[
          _buildSectionHeader('Notas (${matchingNotes.length})', Icons.notes, Colors.amber.shade800),
          ...matchingNotes.map((n) => ListTile(
                leading: Icon(n.type == 'draw' ? Icons.brush : Icons.description, color: Colors.amber.shade800),
                title: Text(n.content.isEmpty ? (n.type == 'draw' ? 'Nota dibujada' : 'Nota') : n.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(DateFormat('d MMM yyyy', 'es_ES').format(n.createdAt)),
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/notas');
                },
              )),
          const Divider(),
        ],
        if (matchingFinances.isNotEmpty) ...[
          _buildSectionHeader('Finanzas (${matchingFinances.length})', Icons.paid, Colors.teal),
          ...matchingFinances.map((f) => ListTile(
                leading: Icon(f.type == 'ingreso' ? Icons.arrow_upward : Icons.arrow_downward, color: f.type == 'ingreso' ? Colors.green : Colors.red),
                title: Text(f.description),
                subtitle: Text('${f.category} • ${DateFormat('d MMM', 'es_ES').format(f.date)}'),
                trailing: Text('${f.amount.toStringAsFixed(2)} €', style: TextStyle(fontWeight: FontWeight.bold, color: f.type == 'ingreso' ? Colors.green : Colors.red)),
                onTap: () {
                  close(context, null);
                  Navigator.pushNamed(context, '/finanzas');
                },
              )),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
