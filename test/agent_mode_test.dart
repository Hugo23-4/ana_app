import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/agent/domain/entities/agent_action_proposal.dart';
import 'package:ana_app/features/agent/domain/usecases/orchestrate_week_usecase.dart';
import 'package:ana_app/features/agent/domain/usecases/execute_agent_plan_usecase.dart';
import 'package:ana_app/features/agent/presentation/notifiers/agent_notifier.dart';
import 'package:ana_app/features/calendar/domain/entities/event.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/projects/domain/entities/project.dart';

void main() {
  group('Agent Mode Tests (§26 del Roadmap - Orquestación Semanal)', () {
    late OrchestrateWeekUseCase orchestrateUseCase;
    late ExecuteAgentPlanUseCase executeUseCase;

    final baseDate = DateTime(2026, 10, 5, 9, 0); // Lunes 5 de octubre 2026

    setUp(() {
      orchestrateUseCase = OrchestrateWeekUseCase();
      executeUseCase = ExecuteAgentPlanUseCase();
    });

    test('OrchestrateWeekUseCase detects event density and proposes restorative breaks', () {
      final events = <Event>[
        Event(id: 'e1', title: 'Reunión de equipo', date: baseDate.add(const Duration(hours: 1)), description: '', createdAt: baseDate),
        Event(id: 'e2', title: 'Comité directivo', date: baseDate.add(const Duration(hours: 3)), description: '', createdAt: baseDate),
        Event(id: 'e3', title: 'Entrevista cliente', date: baseDate.add(const Duration(hours: 5)), description: '', createdAt: baseDate),
      ];

      final plan = orchestrateUseCase(
        events: events,
        pendingTasks: [],
        projects: [],
        startDate: baseDate,
      );

      expect(plan.conflictsDetected, greaterThanOrEqualTo(1));
      final breakProposal = plan.proposals.firstWhere(
        (p) => p.type == AgentActionType.insertRestBreak,
      );
      expect(breakProposal.rationale, contains('pausa evita fatiga'));
      expect(breakProposal.isApproved, isTrue);
    });

    test('OrchestrateWeekUseCase detects tight schedules (< 45 min) as conflict', () {
      final events = <Event>[
        Event(id: 'e1', title: 'Daily', date: baseDate.add(const Duration(hours: 1)), description: '', createdAt: baseDate),
        Event(id: 'e2', title: 'Sprint Review', date: baseDate.add(const Duration(hours: 1, minutes: 30)), description: '', createdAt: baseDate), // 30 min diff
      ];

      final plan = orchestrateUseCase(
        events: events,
        pendingTasks: [],
        projects: [],
        startDate: baseDate,
      );

      expect(plan.conflictsDetected, greaterThanOrEqualTo(1));
      final conflict = plan.proposals.firstWhere(
        (p) => p.type == AgentActionType.resolveEventConflict,
      );
      expect(conflict.title, contains('Margen ajustado'));
    });

    test('OrchestrateWeekUseCase clusters tasks by project affinity', () {
      final project = Project(
        id: 'proj_viaje',
        userId: 'u1',
        title: 'Viaje a Roma',
        description: 'Vacaciones',
        iconEmoji: '✈️',
        createdAt: baseDate,
        taskIds: ['t1'],
      );

      final tasks = <Task>[
        Task(id: 't1', title: 'Reservar hotel en Roma', description: '', completed: false, createdAt: baseDate),
        Task(id: 't2', title: 'Repasar inglés', description: '', completed: false, createdAt: baseDate),
      ];

      final plan = orchestrateUseCase(
        events: [],
        pendingTasks: tasks,
        projects: [project],
        startDate: baseDate,
      );

      expect(plan.tasksRebalanced, equals(2));
      final clusteredProposal = plan.proposals.firstWhere(
        (p) => p.type == AgentActionType.clusterTasksByProject,
      );
      expect(clusteredProposal.relatedProjectId, equals('proj_viaje'));
      expect(clusteredProposal.rationale, contains('Viaje a Roma'));
    });

    test('ExecuteAgentPlanUseCase applies only approved proposals and logs audit entries', () async {
      final proposal1 = AgentActionProposal(
        id: 'prop1',
        type: AgentActionType.balanceDailyWorkload,
        title: 'Mover tarea A',
        rationale: 'Equilibrio de carga',
        targetDate: baseDate,
        proposedSlot: 'Martes',
        isApproved: true,
      );

      final proposal2 = AgentActionProposal(
        id: 'prop2',
        type: AgentActionType.resolveEventConflict,
        title: 'Separar eventos',
        rationale: 'Demasiado juntos',
        targetDate: baseDate,
        proposedSlot: 'Miércoles',
        isApproved: false, // Desaprobada por el usuario
      );

      final plan = WeeklyAgentPlan(
        id: 'test_plan',
        generatedAt: baseDate,
        overview: 'Plan de prueba',
        conflictsDetected: 1,
        tasksRebalanced: 1,
        proposals: [proposal1, proposal2],
      );

      final result = await executeUseCase(plan: plan);

      expect(result.executedCount, equals(1));
      expect(result.logs.length, equals(1));
      expect(result.logs.first.ruleTitle, contains('Modo Agente'));
      expect(result.logs.first.message, contains('Mover tarea A'));
    });

    test('AgentNotifier manages plan generation, toggles and execution reactively', () async {
      final notifier = AgentNotifier(
        orchestrateWeekUseCase: orchestrateUseCase,
        executeAgentPlanUseCase: executeUseCase,
      );

      expect(notifier.activePlan, isNull);
      expect(notifier.isAnalyzing, isFalse);

      final tasks = <Task>[Task(id: 't1', title: 'Comprar bombilla', description: '', completed: false, createdAt: baseDate)];

      await notifier.generatePlan(
        events: [],
        pendingTasks: tasks,
        projects: [],
      );

      expect(notifier.activePlan, isNotNull);
      expect(notifier.activePlan!.proposals.length, equals(1));

      final propId = notifier.activePlan!.proposals.first.id;
      notifier.toggleProposal(propId);
      expect(notifier.activePlan!.proposals.first.isApproved, isFalse);

      notifier.setAllApproved(true);
      expect(notifier.activePlan!.proposals.first.isApproved, isTrue);

      final success = await notifier.executeApprovedPlan();
      expect(success, isTrue);
      expect(notifier.activePlan!.isExecuted, isTrue);
      expect(notifier.lastExecutionResult!.executedCount, equals(1));
    });
  });
}
