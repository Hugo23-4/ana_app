import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/reminders/domain/entities/reminder.dart';

class TodayAgendaItem {
  final String id;
  final String title;
  final String subtitle;
  final DateTime time;
  final bool isEvent; // true for Event, false for Reminder

  TodayAgendaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isEvent,
  });
}

class TodayAgendaSection extends StatelessWidget {
  final List<Event> events;
  final List<Reminder> reminders;

  const TodayAgendaSection({
    super.key,
    required this.events,
    required this.reminders,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final items = <TodayAgendaItem>[
      ...events.map((e) => TodayAgendaItem(
            id: e.id,
            title: e.title,
            subtitle: e.description,
            time: e.date,
            isEvent: true,
          )),
      ...reminders.map((r) => TodayAgendaItem(
            id: r.id,
            title: r.title,
            subtitle: r.description,
            time: r.dateTime,
            isEvent: false,
          )),
    ];

    items.sort((a, b) => a.time.compareTo(b.time));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '📅 Agenda inmediata',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (items.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/calendario'),
                child: const Text('Ver calendario', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF222430), const Color(0xFF1B1D28)]
                    : [Colors.amber.shade50.withValues(alpha: 0.5), Colors.orange.shade50.withValues(alpha: 0.3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? Colors.amber.withValues(alpha: 0.2) : Colors.amber.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Todo despejado para hoy',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'No tienes eventos ni recordatorios programados en este momento.',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final color = item.isEvent ? Colors.indigo : Colors.purple;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (item.isEvent) {
                      Navigator.pushNamed(context, '/calendario');
                    } else {
                      Navigator.pushNamed(context, '/ver-recordatorios');
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF242736) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: color.withValues(alpha: isDark ? 0.3 : 0.18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0.08)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: color.withValues(alpha: 0.25)),
                          ),
                          child: Text(
                            DateFormat('HH:mm').format(item.time),
                            style: TextStyle(
                              color: isDark ? color.shade200 : color.shade700,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (item.subtitle.isNotEmpty)
                                Text(
                                  item.subtitle,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.isEvent ? Icons.event_rounded : Icons.notifications_active_rounded,
                            size: 16,
                            color: isDark ? color.shade200 : color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
