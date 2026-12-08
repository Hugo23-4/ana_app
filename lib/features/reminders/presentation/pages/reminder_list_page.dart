import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/reminder.dart';
import '../notifiers/reminders_notifier.dart';
import 'package:ana_app/core/widgets/empty_state_view.dart';

class ReminderListPage extends StatefulWidget {
  const ReminderListPage({super.key});

  @override
  State<ReminderListPage> createState() => _ReminderListPageState();
}

class _ReminderListPageState extends State<ReminderListPage> {
  void _editReminder(Reminder reminder) {
    final titleController = TextEditingController(text: reminder.title);
    final descController = TextEditingController(text: reminder.description);
    DateTime selectedDateTime = reminder.dateTime;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Editar recordatorio'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Fecha y hora'),
                subtitle: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(selectedDateTime)),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final DateTime? date = await showDatePicker(
                    context: context,
                    initialDate: selectedDateTime,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date == null) return;
                  if (!mounted) return;
                  final TimeOfDay? time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                  );
                  if (time == null) return;

                  setDialogState(() {
                    selectedDateTime = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updated = reminder.copyWith(
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  dateTime: selectedDateTime,
                );
                await context.read<RemindersNotifier>().updateReminder(updated);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
              },
              child: const Text('Guardar'),
            )
          ],
        ),
      ),
    );
  }

  void _deleteReminder(Reminder reminder) async {
    await context.read<RemindersNotifier>().deleteReminder(reminder.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🗑️ Recordatorio eliminado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<RemindersNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('🔔 Recordatorios'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/crear-recordatorio'),
        tooltip: 'Crear recordatorio',
        child: const Icon(Icons.add),
      ),
      body: notifier.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifier.reminders.isEmpty
              ? EmptyStateView(
                  icon: Icons.notifications_none_rounded,
                  title: 'Sin recordatorios activos',
                  description: 'Programa avisos y notificaciones para no pasar por alto tus citas y compromisos.',
                  actionLabel: 'Nuevo recordatorio',
                  actionIcon: Icons.add_alarm_rounded,
                  accentColor: Colors.purple.shade600,
                  onActionPressed: () => Navigator.pushNamed(context, '/crear-recordatorio'),
                )
              : ListView.builder(
                  itemCount: notifier.reminders.length,
                  itemBuilder: (_, index) {
                    final reminder = notifier.reminders[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(reminder.title),
                        subtitle: Text(DateFormat('dd/MM/yyyy HH:mm')
                            .format(reminder.dateTime)),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') _editReminder(reminder);
                            if (value == 'delete') _deleteReminder(reminder);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                                value: 'edit', child: Text('✏️ Editar')),
                            PopupMenuItem(
                                value: 'delete', child: Text('🗑️ Eliminar')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
