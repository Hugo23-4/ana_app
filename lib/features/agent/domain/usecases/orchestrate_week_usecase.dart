import '../entities/agent_action_proposal.dart';
import '../../../calendar/domain/entities/event.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../projects/domain/entities/project.dart';

/// Caso de uso que analiza calendario, tareas y proyectos para orquestar la semana (§26 del Roadmap).
class OrchestrateWeekUseCase {
  WeeklyAgentPlan call({
    required List<Event> events,
    required List<Task> pendingTasks,
    required List<Project> projects,
    DateTime? startDate,
  }) {
    final now = startDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekDays = List.generate(7, (i) => today.add(Duration(days: i)));

    final proposals = <AgentActionProposal>[];
    int conflictsDetected = 0;
    int tasksRebalanced = 0;

    // 1. Agrupar eventos por día para detectar sobrecarga y conflictos
    final eventsByDay = <int, List<Event>>{};
    for (int i = 0; i < 7; i++) {
      final day = weekDays[i];
      final dayEvents = events.where((e) {
        return e.date.year == day.year && e.date.month == day.month && e.date.day == day.day;
      }).toList();
      dayEvents.sort((a, b) => a.date.compareTo(b.date));
      eventsByDay[i] = dayEvents;
    }

    // 2. Detectar solapamientos o reuniones consecutivas sin descanso
    for (int i = 0; i < 7; i++) {
      final dayEvents = eventsByDay[i] ?? [];
      final day = weekDays[i];
      final dayName = _getDayName(day);

      if (dayEvents.length >= 3) {
        conflictsDetected++;
        proposals.add(AgentActionProposal(
          id: 'break_${day.millisecondsSinceEpoch}',
          type: AgentActionType.insertRestBreak,
          title: 'Pausa reparadora de 20 min en $dayName',
          rationale: 'Tienes ${dayEvents.length} eventos programados. Una pausa evita fatiga cognitiva.',
          targetDate: day,
          originalSlot: null,
          proposedSlot: '14:30 - 14:50',
          isApproved: true,
        ));
      }

      // Comprobar eventos con diferencia de menos de 15 min
      for (int j = 0; j < dayEvents.length - 1; j++) {
        final current = dayEvents[j];
        final next = dayEvents[j + 1];
        final diff = next.date.difference(current.date).inMinutes;
        if (diff < 45 && diff >= 0) {
          conflictsDetected++;
          proposals.add(AgentActionProposal(
            id: 'conflict_${current.id}_${next.id}',
            type: AgentActionType.resolveEventConflict,
            title: 'Margen ajustado: ${current.title} y ${next.title}',
            rationale: 'Están a solo $diff min de distancia en $dayName. Se recomienda margen para imprevistos.',
            targetDate: day,
            originalSlot: '${_formatTime(current.date)} - ${_formatTime(next.date)}',
            proposedSlot: 'Añadir 15 min de colchón',
            isApproved: true,
          ));
        }
      }
    }

    // 3. Orquestar y balancear tareas pendientes
    // Priorizar tareas vinculadas a proyectos activos
    final uncompleted = pendingTasks.where((t) => !t.completed).toList();
    int currentDayIdx = 0;

    for (final task in uncompleted) {
      Project? matchedProject;
      for (final p in projects) {
        if (p.taskIds.contains(task.id) ||
            task.title.toLowerCase().contains(p.title.toLowerCase())) {
          matchedProject = p;
          break;
        }
      }

      // Encontrar el día con menos eventos y tareas ya propuestas
      int bestDayIdx = 0;
      int lowestLoad = 999;
      for (int i = 0; i < 5; i++) { // Lunes a viernes preferentemente
        final eventCount = (eventsByDay[i] ?? []).length;
        final proposedCount = proposals.where((p) => p.targetDate.day == weekDays[i].day).length;
        final load = eventCount * 2 + proposedCount;
        if (load < lowestLoad) {
          lowestLoad = load;
          bestDayIdx = i;
        }
      }

      final targetDay = weekDays[bestDayIdx];
      final targetDayName = _getDayName(targetDay);

      if (matchedProject != null) {
        tasksRebalanced++;
        proposals.add(AgentActionProposal(
          id: 'task_${task.id}',
          type: AgentActionType.clusterTasksByProject,
          title: 'Agrupar "${task.title}" con proyecto ${matchedProject.title}',
          rationale: 'Agrupar tareas del proyecto ${matchedProject.title} en $targetDayName maximiza el foco.',
          relatedProjectId: matchedProject.id,
          relatedProjectTitle: matchedProject.title,
          targetDate: targetDay,
          originalSlot: 'Sin horario asignado',
          proposedSlot: '$targetDayName (Bloque de foco)',
          isApproved: true,
        ));
      } else {
        tasksRebalanced++;
        final dayName = _getDayName(weekDays[currentDayIdx % 5]);
        proposals.add(AgentActionProposal(
          id: 'task_${task.id}',
          type: AgentActionType.balanceDailyWorkload,
          title: 'Asignar "${task.title}" a $dayName',
          rationale: 'Distribución equilibrada para no saturar tu inicio de semana.',
          targetDate: weekDays[currentDayIdx % 5],
          originalSlot: 'Pendiente',
          proposedSlot: '$dayName por la mañana',
          isApproved: true,
        ));
        currentDayIdx++;
      }
    }

    final overview = proposals.isEmpty
        ? 'Tu semana está despejada y en perfecto equilibrio. No se requieren cambios.'
        : 'Ana ha analizado ${events.length} eventos, ${uncompleted.length} tareas y ${projects.length} proyectos. Se proponen ${proposals.length} optimizaciones para evitar saturación y maximizar tu tiempo.';

    return WeeklyAgentPlan(
      id: 'agent_plan_${now.millisecondsSinceEpoch}',
      generatedAt: now,
      overview: overview,
      conflictsDetected: conflictsDetected,
      tasksRebalanced: tasksRebalanced,
      proposals: proposals,
      isExecuted: false,
    );
  }

  String _getDayName(DateTime date) {
    const days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return days[date.weekday - 1];
  }

  String _formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
