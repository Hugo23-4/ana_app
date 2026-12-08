import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/project.dart';
import '../notifiers/project_notifier.dart';
import 'package:ana_app/features/tasks/presentation/notifiers/task_notifier.dart';
import 'package:ana_app/features/notes/presentation/notifiers/notes_notifier.dart';
import 'package:ana_app/features/calendar/presentation/notifiers/calendar_notifier.dart';
import 'package:ana_app/features/shopping/presentation/notifiers/shopping_notifier.dart';
import 'package:ana_app/features/finances/presentation/notifiers/finances_notifier.dart';
import 'package:ana_app/features/assistant/presentation/notifiers/assistant_notifier.dart';
import 'package:ana_app/core/services/context_engine.dart';

class ProjectDetailPage extends StatelessWidget {
  final Project project;

  const ProjectDetailPage({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final taskNotifier = context.watch<TaskNotifier>();
    final notesNotifier = context.watch<NotesNotifier>();
    final calendarNotifier = context.watch<CalendarNotifier>();
    final shoppingNotifier = context.watch<ShoppingNotifier>();
    final financesNotifier = context.watch<FinancesNotifier>();

    final bundle = ContextEngine.assembleProjectBundle(
      project: project,
      allTasks: taskNotifier.tasks,
      allNotes: notesNotifier.notes,
      allEvents: calendarNotifier.events,
      allShopping: [
        ...shoppingNotifier.pendingItems,
        ...shoppingNotifier.purchasedItems,
      ],
      allFinances: financesNotifier.entries,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${project.iconEmoji} ${project.title}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up_outlined),
            tooltip: 'Resumen hablado de Ana',
            onPressed: () {
              final snapshot = ContextEngine.queryContext(
                query: project.title,
                projects: [project],
                tasks: taskNotifier.tasks,
                notes: notesNotifier.notes,
                events: calendarNotifier.events,
                shoppingItems: [
                  ...shoppingNotifier.pendingItems,
                  ...shoppingNotifier.purchasedItems,
                ],
                financeEntries: financesNotifier.entries,
              );
              context.read<AssistantNotifier>().speak(snapshot.naturalLanguageSummary);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(snapshot.naturalLanguageSummary)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar proyecto',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Eliminar Proyecto'),
                  content: Text('¿Deseas eliminar "${project.title}"? Los elementos individuales no se borrarán.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                await context.read<ProjectNotifier>().deleteProject(project.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner de cabecera
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF26262E) : Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(project.iconEmoji, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.title,
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (project.description.isNotEmpty)
                            Text(
                              project.description,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: bundle.taskProgress,
                    minHeight: 8,
                    color: Colors.indigo,
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progreso: ${(bundle.taskProgress * 100).toInt()}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Gasto total: ${bundle.totalSpent.toStringAsFixed(2)} €',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 📋 TAREAS
          _buildSectionHeader('Tareas vinculadas (${bundle.tasks.length})', Icons.task, Colors.green),
          if (bundle.tasks.isEmpty)
            _buildEmptySection('No hay tareas vinculadas a este proyecto.')
          else
            ...bundle.tasks.map((t) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Checkbox(
                    value: t.completed,
                    activeColor: Colors.green,
                    onChanged: (_) => taskNotifier.toggleCompleted(t),
                  ),
                  title: Text(t.title, style: TextStyle(decoration: t.completed ? TextDecoration.lineThrough : null)),
                  subtitle: t.description.isNotEmpty ? Text(t.description) : null,
                )),

          const SizedBox(height: 16),

          // 📅 EVENTOS
          _buildSectionHeader('Eventos agendados (${bundle.events.length})', Icons.event, Colors.blue),
          if (bundle.events.isEmpty)
            _buildEmptySection('No hay eventos agendados.')
          else
            ...bundle.events.map((e) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event, color: Colors.blue),
                  title: Text(e.title),
                  subtitle: Text(DateFormat('d MMM yyyy, HH:mm', 'es_ES').format(e.date)),
                )),

          const SizedBox(height: 16),

          // 🛒 COMPRAS
          _buildSectionHeader('Compras asociadas (${bundle.shoppingItems.length})', Icons.shopping_bag, Colors.orange),
          if (bundle.shoppingItems.isEmpty)
            _buildEmptySection('No hay compras asociadas.')
          else
            ...bundle.shoppingItems.map((s) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Checkbox(
                    value: s.isBought,
                    activeColor: Colors.orange,
                    onChanged: (_) => shoppingNotifier.toggleItemBought(s.id),
                  ),
                  title: Text(s.name, style: TextStyle(decoration: s.isBought ? TextDecoration.lineThrough : null)),
                  subtitle: Text('${s.category} (x${s.quantity})'),
                )),

          const SizedBox(height: 16),

          // 💰 GASTOS Y FINANZAS
          _buildSectionHeader('Movimientos financieros (${bundle.financeEntries.length})', Icons.paid, Colors.teal),
          if (bundle.financeEntries.isEmpty)
            _buildEmptySection('Sin gastos registrados.')
          else
            ...bundle.financeEntries.map((f) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(f.type == 'ingreso' ? Icons.arrow_upward : Icons.arrow_downward, color: f.type == 'ingreso' ? Colors.green : Colors.red),
                  title: Text(f.description),
                  subtitle: Text('${f.category} • ${DateFormat('d MMM yyyy', 'es_ES').format(f.date)}'),
                  trailing: Text(
                    '${f.amount.toStringAsFixed(2)} €',
                    style: TextStyle(fontWeight: FontWeight.bold, color: f.type == 'ingreso' ? Colors.green : Colors.red),
                  ),
                )),

          const SizedBox(height: 16),

          // 📝 NOTAS
          _buildSectionHeader('Notas relacionadas (${bundle.notes.length})', Icons.notes, Colors.amber.shade800),
          if (bundle.notes.isEmpty)
            _buildEmptySection('No hay notas vinculadas.')
          else
            ...bundle.notes.map((n) => Card(
                  elevation: 0,
                  color: isDark ? const Color(0xFF2E2E36) : Colors.amber.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(n.content, style: const TextStyle(fontSize: 13)),
                  ),
                )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySection(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontStyle: FontStyle.italic),
      ),
    );
  }
}
