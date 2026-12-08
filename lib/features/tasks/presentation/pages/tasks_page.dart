import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/task.dart';
import '../notifiers/task_notifier.dart';
import 'package:ana_app/core/widgets/empty_state_view.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showTaskDialog({Task? task}) {
    final isEditing = task != null;
    if (isEditing) {
      _titleController.text = task.title;
      _descController.text = task.description;
    } else {
      _titleController.clear();
      _descController.clear();
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(isEditing ? 'Editar tarea' : 'Nueva tarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(dialogCtx).pop(),
          ),
          ElevatedButton(
            child: Text(isEditing ? 'Actualizar' : 'Guardar'),
            onPressed: () async {
              final title = _titleController.text.trim();
              final desc = _descController.text.trim();
              if (title.isEmpty) return;

              final notifier = context.read<TaskNotifier>();
              if (isEditing) {
                await notifier.updateTask(task.copyWith(
                  title: title,
                  description: desc,
                ));
              } else {
                await notifier.addTask(title, desc);
              }

              if (dialogCtx.mounted) {
                Navigator.of(dialogCtx).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Task task) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('¿Eliminar tarea?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<TaskNotifier>().deleteTask(task.id);
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<TaskNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Tareas'),
        centerTitle: true,
      ),
      body: notifier.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifier.tasks.isEmpty
              ? EmptyStateView(
                  icon: Icons.checklist_rounded,
                  title: 'Todo al día',
                  description: 'No tienes tareas pendientes ahora mismo.\n¿Quieres crear una nueva tarea para organizarte?',
                  actionLabel: 'Crear nueva tarea',
                  actionIcon: Icons.add_task_rounded,
                  accentColor: Colors.indigo,
                  onActionPressed: () => _showTaskDialog(),
                )
              : ListView.builder(
                  itemCount: notifier.tasks.length,
                  itemBuilder: (_, index) {
                    final task = notifier.tasks[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            task.completed
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: task.completed ? Colors.green : Colors.grey,
                          ),
                          onPressed: () => notifier.toggleCompleted(task),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: task.description.isNotEmpty
                            ? Text(task.description)
                            : null,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showTaskDialog(task: task);
                            } else if (value == 'delete') {
                              _confirmDelete(task);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'edit', child: Text('Editar')),
                            const PopupMenuItem(
                                value: 'delete', child: Text('Eliminar')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        tooltip: 'Nueva tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}
