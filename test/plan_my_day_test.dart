import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/plan_my_day/domain/entities/day_schedule_block.dart';
import 'package:ana_app/features/plan_my_day/domain/usecases/generate_day_plan_usecase.dart';

void main() {
  group('DayScheduleBlock Entity Tests', () {
    test('Calculates duration and formatted time correctly', () {
      final block = DayScheduleBlock(
        id: 'b1',
        title: 'Estudio intensivo',
        startTime: DateTime(2026, 9, 30, 9, 30),
        endTime: DateTime(2026, 9, 30, 10, 30),
        type: 'task',
      );

      expect(block.durationMinutes, equals(60));
      expect(block.timeFormatted, equals('09:30 - 10:30'));
      expect(block.isBreak, isFalse);
      expect(block.isFixedEvent, isFalse);
    });
  });

  group('GenerateDayPlanUseCase Tests (Smart Scheduling)', () {
    late GenerateDayPlanUseCase useCase;
    final now = DateTime(2026, 9, 30, 9, 0);

    setUp(() {
      useCase = GenerateDayPlanUseCase();
    });

    test('Parses compound prompt into realistic time blocks and adds restorative breaks', () {
      final prompt = 'Tengo que estudiar, hacer la compra, entrenar y terminar el proyecto';

      final proposal = useCase.call(
        existingEvents: [],
        pendingTasks: [],
        userPrompt: prompt,
        targetDate: now,
        startFromTime: DateTime(2026, 9, 30, 9, 30),
      );

      expect(proposal.blocks.isNotEmpty, isTrue);
      // Debe haber bloques de trabajo y al menos 1 descanso
      final taskBlocks = proposal.blocks.where((b) => !b.isBreak).toList();
      final breakBlocks = proposal.blocks.where((b) => b.isBreak).toList();

      expect(taskBlocks.length, greaterThanOrEqualTo(4));
      expect(breakBlocks.isNotEmpty, isTrue);
      expect(breakBlocks.first.title, contains('Descanso'));
      expect(proposal.totalFocusMinutes, greaterThan(0));
      expect(proposal.totalBreakMinutes, greaterThan(0));
    });

    test('Respects existing calendar events and avoids overlaps', () {
      final fixedEvent = Event(
        id: 'ev_reunion',
        title: 'Reunión con cliente',
        description: '',
        date: DateTime(2026, 9, 30, 11, 0), // 11:00 a 12:00
        createdAt: now,
      );

      final proposal = useCase.call(
        existingEvents: [fixedEvent],
        pendingTasks: [],
        userPrompt: 'Tengo que preparar informe y enviar correos',
        targetDate: now,
        startFromTime: DateTime(2026, 9, 30, 10, 0),
      );

      final scheduledFixed = proposal.blocks.firstWhere((b) => b.isFixedEvent);
      expect(scheduledFixed.title, equals('Reunión con cliente'));
      expect(scheduledFixed.startTime.hour, equals(11));

      // Las tareas posteriores no deben solaparse con las 11:00
      final subsequentTasks = proposal.blocks.where((b) => b.startTime.isAfter(scheduledFixed.startTime)).toList();
      for (final t in subsequentTasks) {
        if (t.id != scheduledFixed.id) {
          expect(t.startTime.isAfter(scheduledFixed.endTime) || t.startTime == scheduledFixed.endTime, isTrue);
        }
      }
    });

    test('Falls back to pending tasks when user prompt is empty', () {
      final pendingTasks = [
        Task(id: 't1', title: 'Revisar finanzas', description: '', createdAt: now),
        Task(id: 't2', title: 'Llamar al fontanero', description: '', createdAt: now),
      ];

      final proposal = useCase.call(
        existingEvents: [],
        pendingTasks: pendingTasks,
        userPrompt: '',
        targetDate: now,
      );

      expect(proposal.blocks.any((b) => b.title.contains('finanzas')), isTrue);
      expect(proposal.blocks.any((b) => b.title.contains('fontanero')), isTrue);
    });
  });
}
