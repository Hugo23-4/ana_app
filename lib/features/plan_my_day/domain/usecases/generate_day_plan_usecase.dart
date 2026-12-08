import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import '../entities/day_schedule_block.dart';
import '../entities/day_plan_proposal.dart';

class GenerateDayPlanUseCase {
  DayPlanProposal call({
    required List<Event> existingEvents,
    required List<Task> pendingTasks,
    String? userPrompt,
    DateTime? targetDate,
    DateTime? startFromTime,
  }) {
    final now = targetDate ?? DateTime.now();
    final isLateNight = now.hour >= 21;
    final effectiveDate = (isLateNight && targetDate == null)
        ? now.add(const Duration(days: 1))
        : now;
    final todayStart = DateTime(effectiveDate.year, effectiveDate.month, effectiveDate.day);

    // 1. Extraer ítems a planificar
    final itemsToPlan = <String>[];
    if (userPrompt != null && userPrompt.trim().isNotEmpty) {
      final clean = userPrompt
          .replaceAll(RegExp(r'^(tengo que|debo|hay que|quiero|necesito)\s+', caseSensitive: false), '')
          .trim();

      // Separar por comas, " y ", " e ", o saltos de línea
      final parts = clean.split(RegExp(r',\s*|\s+y\s+|\s+e\s+|\n+'));
      for (final p in parts) {
        final item = p.trim();
        if (item.isNotEmpty) {
          itemsToPlan.add(_capitalize(item));
        }
      }
    }

    if (itemsToPlan.isEmpty) {
      // Si no hay texto, usar las tareas pendientes
      final uncompleted = pendingTasks.where((t) => !t.completed).toList();
      for (final t in uncompleted) {
        itemsToPlan.add(t.title);
      }
    }

    if (itemsToPlan.isEmpty) {
      itemsToPlan.addAll(['Avanzar objetivo principal', 'Organización y lectura']);
    }

    // 2. Extraer eventos fijos del día objetivo
    final todayEvents = existingEvents.where((e) {
      return e.date.year == effectiveDate.year &&
          e.date.month == effectiveDate.month &&
          e.date.day == effectiveDate.day;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final fixedBlocks = <DayScheduleBlock>[];
    for (final e in todayEvents) {
      final end = e.date.add(const Duration(minutes: 60));
      fixedBlocks.add(DayScheduleBlock(
        id: 'event_${e.id}',
        title: e.title,
        startTime: e.date,
        endTime: end,
        type: 'event',
        isFixedEvent: true,
        relatedEventId: e.id,
      ));
    }

    // 3. Algoritmo de encaje inteligente de bloques con descansos
    DateTime cursor;
    if (startFromTime != null) {
      cursor = startFromTime;
    } else if (isLateNight && targetDate == null) {
      cursor = DateTime(effectiveDate.year, effectiveDate.month, effectiveDate.day, 9, 0);
    } else {
      final hour = now.hour < 9 ? 9 : (now.minute < 30 ? now.hour : now.hour + 1);
      cursor = DateTime(now.year, now.month, now.day, hour, 0);
    }

    final allBlocks = <DayScheduleBlock>[];
    // Agregar bloques fijos que ocurran antes o durante
    int itemIndex = 0;
    int workBlocksCount = 0;
    int totalFocusMin = 0;
    int totalBreakMin = 0;

    while (itemIndex < itemsToPlan.length && cursor.hour < 22) {
      // Comprobar si hay un evento fijo en o cerca de esta hora
      final conflictingEvent = fixedBlocks.firstWhere(
        (fb) => fb.startTime.isBefore(cursor.add(const Duration(minutes: 40))) && fb.endTime.isAfter(cursor),
        orElse: () => DayScheduleBlock(
          id: '',
          title: '',
          startTime: cursor,
          endTime: cursor,
          type: '',
        ),
      );

      if (conflictingEvent.id.isNotEmpty) {
        if (!allBlocks.any((b) => b.id == conflictingEvent.id)) {
          allBlocks.add(conflictingEvent);
          totalFocusMin += conflictingEvent.durationMinutes;
        }
        cursor = conflictingEvent.endTime.add(const Duration(minutes: 10)); // Pequeña pausa
        continue;
      }

      // Si llevamos 2 bloques de trabajo seguidos, añadir descanso
      if (workBlocksCount > 0 && workBlocksCount % 2 == 0) {
        final breakEnd = cursor.add(const Duration(minutes: 20));
        allBlocks.add(DayScheduleBlock(
          id: 'break_${cursor.millisecondsSinceEpoch}',
          title: '☕ Descanso reparador',
          startTime: cursor,
          endTime: breakEnd,
          type: 'break',
          isBreak: true,
        ));
        totalBreakMin += 20;
        cursor = breakEnd;
        workBlocksCount = 0;
        continue;
      }

      // Planificar tarea
      final itemTitle = itemsToPlan[itemIndex];
      final duration = _estimateDuration(itemTitle);
      final blockEnd = cursor.add(Duration(minutes: duration));

      allBlocks.add(DayScheduleBlock(
        id: 'task_plan_${cursor.millisecondsSinceEpoch}',
        title: itemTitle,
        startTime: cursor,
        endTime: blockEnd,
        type: 'task',
      ));

      totalFocusMin += duration;
      workBlocksCount++;
      itemIndex++;
      cursor = blockEnd.add(const Duration(minutes: 10)); // 10 min de transición
    }

    // Agregar cualquier evento fijo restante que no se haya añadido
    for (final fb in fixedBlocks) {
      if (!allBlocks.any((b) => b.id == fb.id)) {
        allBlocks.add(fb);
      }
    }

    allBlocks.sort((a, b) => a.startTime.compareTo(b.startTime));

    final scheduledTasks = allBlocks.where((b) => !b.isBreak && !b.isFixedEvent).length;
    final summary = 'He organizado $scheduledTasks actividades y '
        '${allBlocks.where((b) => b.isBreak).length} descansos respetando '
        '${fixedBlocks.length} eventos fijados en tu calendario.';

    return DayPlanProposal(
      date: todayStart,
      blocks: allBlocks,
      summary: summary,
      totalFocusMinutes: totalFocusMin,
      totalBreakMinutes: totalBreakMin,
    );
  }

  int _estimateDuration(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('compra') || lower.contains('comprar') || lower.contains('llamar') || lower.contains('correo')) {
      return 30;
    }
    if (lower.contains('estudiar') || lower.contains('tesis') || lower.contains('proyecto') || lower.contains('informe')) {
      return 60;
    }
    if (lower.contains('entrenar') || lower.contains('gimnasio') || lower.contains('correr')) {
      return 50;
    }
    return 45;
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
