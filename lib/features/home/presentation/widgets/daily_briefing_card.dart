import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/reminders/domain/entities/reminder.dart';
import 'package:ana_app/features/assistant/presentation/notifiers/assistant_notifier.dart';
import 'package:ana_app/features/integrations/presentation/notifiers/integrations_notifier.dart';
import 'package:ana_app/features/integrations/presentation/widgets/news_briefing_sheet.dart';
import 'package:ana_app/features/integrations/domain/entities/weather_info.dart';
import 'package:ana_app/features/integrations/domain/entities/news_item.dart';

class DailyBriefingCard extends StatelessWidget {
  final List<Event> todayEvents;
  final List<Task> pendingTasks;
  final List<Reminder> todayReminders;
  final int pendingPurchases;
  final Function(Task)? onToggleTask;

  const DailyBriefingCard({
    super.key,
    required this.todayEvents,
    required this.pendingTasks,
    required this.todayReminders,
    required this.pendingPurchases,
    this.onToggleTask,
  });

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 20) return 'Buenas tardes';
    return 'Buenas noches';
  }

  String _buildSpokenSummary([WeatherInfo? weather]) {
    final greeting = _getTimeGreeting();
    final buffer = StringBuffer('$greeting. ');

    if (weather != null) {
      buffer.write('En ${weather.city} hace ${weather.temperatureCelsius.round()} grados y está ${weather.condition}. ');
      if (weather.hasRainWarning) {
        buffer.write('Aviso meteorológico: ${weather.advisoryMessage ?? "probabilidad de lluvia"}. ');
      }
    }

    if (todayEvents.isEmpty && pendingTasks.isEmpty && todayReminders.isEmpty) {
      buffer.write('Hoy tienes la agenda despejada, sin eventos ni tareas pendientes.');
      return buffer.toString();
    }

    buffer.write('Hoy tienes: ');
    if (todayEvents.isNotEmpty) {
      buffer.write('${todayEvents.length} evento${todayEvents.length > 1 ? 's' : ''}, ');
    }
    if (pendingTasks.isNotEmpty) {
      buffer.write('${pendingTasks.length} tarea${pendingTasks.length > 1 ? 's' : ''} pendiente${pendingTasks.length > 1 ? 's' : ''}, ');
    }
    if (todayReminders.isNotEmpty) {
      buffer.write('${todayReminders.length} recordatorio${todayReminders.length > 1 ? 's' : ''}. ');
    }

    if (pendingTasks.isNotEmpty) {
      buffer.write('Lo más importante para hoy: ${pendingTasks.first.title}. ');
    }

    buffer.write('¿Quieres que te ayude a organizar tu día?');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final greeting = _getTimeGreeting();
    final topTask = pendingTasks.isNotEmpty ? pendingTasks.first : null;

    final integrationsNotifier = context.watch<IntegrationsNotifier>();
    final weather = integrationsNotifier.isWeatherEnabled ? integrationsNotifier.weather : null;
    final news = integrationsNotifier.isNewsEnabled ? integrationsNotifier.news : <NewsItem>[];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF222538), const Color(0xFF181A26)]
              : [const Color(0xFFF8FAFF), const Color(0xFFEEF2FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? Colors.indigo.withValues(alpha: 0.35) : Colors.indigo.withValues(alpha: 0.15),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con saludo y botón de voz
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.shade300, Colors.orange.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text('☀️', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting, este es tu día',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: isDark ? Colors.white : Colors.indigo.shade900,
                      ),
                    ),
                    Text(
                      'Resumen proactivo de Ana',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.indigo.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: 'Escuchar resumen con Ana',
                child: Material(
                  color: Colors.indigo.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      final text = _buildSpokenSummary(weather);
                      context.read<AssistantNotifier>().speak(text);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 20,
                        color: isDark ? Colors.indigo.shade200 : Colors.indigo.shade700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Puntos del día (Eventos)
          if (todayEvents.isNotEmpty) ...[
            ...todayEvents.take(3).map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          DateFormat('HH:mm').format(e.date),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 6),
          ],

          // Chips informativos
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (weather != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.cyan.withValues(alpha: 0.15) : Colors.cyan.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.cyan.withValues(alpha: isDark ? 0.3 : 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(weather.iconEmoji, style: const TextStyle(fontSize: 11)),
                        const SizedBox(width: 4),
                        Text(
                          '${weather.city} ${weather.temperatureCelsius.round()}°C',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.cyanAccent : Colors.cyan.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (news.isNotEmpty)
                  InkWell(
                    onTap: () => NewsBriefingSheet.show(context, news),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.amber.withValues(alpha: 0.15) : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: isDark ? 0.35 : 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📰', style: TextStyle(fontSize: 11)),
                          const SizedBox(width: 4),
                          Text(
                            '3 noticias',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.amberAccent : Colors.amber.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (pendingTasks.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withValues(alpha: isDark ? 0.15 : 0.07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.indigo.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '📋 ${pendingTasks.length} pendientes',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.indigo.shade200 : Colors.indigo.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (todayReminders.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: isDark ? 0.15 : 0.07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.purple.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '🔔 ${todayReminders.length} avisos',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.purple.shade200 : Colors.purple.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (pendingPurchases > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: isDark ? 0.15 : 0.07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '🛒 $pendingPurchases compras',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.orange.shade200 : Colors.orange.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Lo más importante (Focus Task)
          if (topTask != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2F40) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.indigo.withValues(alpha: 0.3) : Colors.indigo.shade100,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.circle_outlined, color: Colors.indigo, size: 20),
                    tooltip: 'Completar tarea importante',
                    onPressed: onToggleTask != null ? () => onToggleTask!(topTask) : null,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Prioridad de hoy',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.indigo,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          topTask.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.indigo.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 8),

          // Pregunta proactiva de Ana
          Row(
            children: [
              Expanded(
                child: Text(
                  '¿Quieres que organice tu día?',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo.shade500, Colors.deepPurple.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.indigo.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pushNamed(context, '/plan-my-day'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Planificar día',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
