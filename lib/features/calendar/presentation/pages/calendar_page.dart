import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/event.dart';
import '../notifiers/calendar_notifier.dart';
import 'calendar_year_page.dart';

class CalendarPage extends StatefulWidget {
  final DateTime? initialFocusedDay;
  const CalendarPage({super.key, this.initialFocusedDay});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.initialFocusedDay ?? DateTime.now();
    _selectedDay = _focusedDay;
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
  }

  void _showEventDialog({Event? event}) {
    final isEditing = event != null;
    final titleController = TextEditingController(text: event?.title ?? '');
    final descController =
        TextEditingController(text: event?.description ?? '');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(isEditing ? 'Editar evento' : 'Nuevo evento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Descripción'),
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
              final title = titleController.text.trim();
              final desc = descController.text.trim();
              if (title.isEmpty) return;

              final notifier = context.read<CalendarNotifier>();
              if (isEditing) {
                await notifier.updateEvent(event.copyWith(
                  title: title,
                  description: desc,
                ));
              } else {
                await notifier.addEvent(title, desc, _selectedDay);
              }

              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }
            },
            child: Text(isEditing ? 'Actualizar' : 'Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Event event) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('¿Eliminar evento?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<CalendarNotifier>().deleteEvent(event.id);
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

  void _goToToday() {
    setState(() {
      _focusedDay = DateTime.now();
      _selectedDay = DateTime.now();
    });
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + offset, 1);
    });
  }

  void _goToYearView() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CalendarYearPage()),
    );
  }

  void _showBottomMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('➕ Crear evento'),
              onTap: () {
                Navigator.pop(context);
                _showEventDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.task),
              title: const Text('📝 Crear tarea'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/tareas');
              },
            ),
            ListTile(
              leading: const Icon(Icons.note_add),
              title: const Text('🗒️ Crear nota'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notas');
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text('🔔 Crear recordatorio'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/crear-recordatorio');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CalendarNotifier>();
    final currentMonth = DateFormat.yMMMM('es_ES').format(_focusedDay);
    final selectedEvents = notifier.getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario'),
        centerTitle: true,
        actions: [
          IconButton(
              icon: const Icon(Icons.today),
              tooltip: 'Hoy',
              onPressed: _goToToday),
          IconButton(
              icon: const Icon(Icons.grid_view),
              tooltip: 'Vista anual',
              onPressed: _goToYearView),
          PopupMenuButton<CalendarFormat>(
            icon: const Icon(Icons.calendar_view_month),
            initialValue: _calendarFormat,
            onSelected: (format) => setState(() => _calendarFormat = format),
            itemBuilder: (context) => const [
              PopupMenuItem(value: CalendarFormat.month, child: Text('Mes')),
              PopupMenuItem(value: CalendarFormat.week, child: Text('Semana')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1)),
              Text(currentMonth,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1)),
            ],
          ),
          TableCalendar<Event>(
            focusedDay: _focusedDay,
            firstDay: DateTime(2020),
            lastDay: DateTime(2100),
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: (day) => notifier.getEventsForDay(day),
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) =>
                setState(() => _calendarFormat = format),
            onDaySelected: _onDaySelected,
            onPageChanged: (focusedDay) => _focusedDay = focusedDay,
            calendarStyle: const CalendarStyle(
              markerDecoration:
                  BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(
                  color: Colors.indigoAccent, shape: BoxShape.circle),
              selectedDecoration:
                  BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: notifier.isLoading
                ? const Center(child: CircularProgressIndicator())
                : selectedEvents.isEmpty
                    ? const Center(child: Text('No hay eventos para este día'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: selectedEvents.length,
                        itemBuilder: (_, index) {
                          final event = selectedEvents[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            child: ListTile(
                              title: Text(event.title),
                              subtitle: event.description.isNotEmpty
                                  ? Text(event.description)
                                  : null,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showEventDialog(event: event);
                                  } else if (value == 'delete') {
                                    _confirmDelete(event);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Editar')),
                                  PopupMenuItem(
                                      value: 'delete', child: Text('Eliminar')),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showBottomMenu,
        tooltip: '➕ Menú de acciones',
        child: const Icon(Icons.add),
      ),
    );
  }
}
