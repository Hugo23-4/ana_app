import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../notifiers/project_notifier.dart';
import 'package:ana_app/features/tasks/presentation/notifiers/task_notifier.dart';
import 'package:ana_app/features/notes/presentation/notifiers/notes_notifier.dart';
import 'package:ana_app/features/calendar/presentation/notifiers/calendar_notifier.dart';
import 'package:ana_app/features/shopping/presentation/notifiers/shopping_notifier.dart';
import 'package:ana_app/features/finances/presentation/notifiers/finances_notifier.dart';
import 'package:ana_app/core/services/context_engine.dart';
import 'project_detail_page.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  void _showCreateProjectDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedEmoji = '✈️';
    final emojis = ['✈️', '🏠', '💼', '🎓', '🎨', '🚀', '❤️', '💡', '🏋️', '🛒'];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nuevo Proyecto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título del proyecto (ej. Viaje a Roma)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción / Objetivo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Icono representativo:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: emojis.map((emoji) {
                    final isSel = emoji == selectedEmoji;
                    return InkWell(
                      onTap: () => setState(() => selectedEmoji = emoji),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSel ? Colors.indigo.withValues(alpha: 0.2) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSel ? Colors.indigo : Colors.transparent),
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 20)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isNotEmpty) {
                  context.read<ProjectNotifier>().addProject(
                        title: title,
                        description: descController.text.trim(),
                        iconEmoji: selectedEmoji,
                      );
                  Navigator.pop(dialogCtx);
                }
              },
              child: const Text('Crear Proyecto'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final projectNotifier = context.watch<ProjectNotifier>();
    final taskNotifier = context.watch<TaskNotifier>();
    final notesNotifier = context.watch<NotesNotifier>();
    final calendarNotifier = context.watch<CalendarNotifier>();
    final shoppingNotifier = context.watch<ShoppingNotifier>();
    final financesNotifier = context.watch<FinancesNotifier>();

    final projects = projectNotifier.projects;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📁 Proyectos'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateProjectDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Proyecto'),
      ),
      body: projectNotifier.isLoading
          ? const Center(child: CircularProgressIndicator())
          : projects.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📁', style: TextStyle(fontSize: 54)),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes proyectos activos todavía',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Un proyecto reúne tareas, notas, calendario, compras y gastos bajo un mismo objetivo (ej. Viaje, Reforma, Exámenes).',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => _showCreateProjectDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Crear mi primer proyecto'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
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

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      color: isDark ? const Color(0xFF26262E) : Colors.white,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailPage(project: project),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(project.iconEmoji, style: const TextStyle(fontSize: 22)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          project.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (project.description.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            project.description,
                                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Barra de progreso de tareas del proyecto
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: bundle.taskProgress,
                                        minHeight: 6,
                                        color: Colors.indigo,
                                        backgroundColor: Colors.grey.shade200,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${bundle.completedTasksCount}/${bundle.tasks.length} tareas',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Badges de elementos vinculados
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (bundle.events.isNotEmpty)
                                    _buildBadge('📅 ${bundle.events.length} evento(s)', Colors.blue),
                                  if (bundle.shoppingItems.isNotEmpty)
                                    _buildBadge('🛒 ${bundle.shoppingItems.length} compra(s)', Colors.orange),
                                  if (bundle.notes.isNotEmpty)
                                    _buildBadge('📝 ${bundle.notes.length} nota(s)', Colors.amber.shade800),
                                  if (bundle.totalSpent > 0)
                                    _buildBadge('💰 ${bundle.totalSpent.toStringAsFixed(0)} €', Colors.teal),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
