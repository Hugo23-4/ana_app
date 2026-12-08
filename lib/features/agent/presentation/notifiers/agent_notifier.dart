import 'package:flutter/material.dart';
import '../../domain/entities/agent_action_proposal.dart';
import '../../domain/usecases/orchestrate_week_usecase.dart';
import '../../domain/usecases/execute_agent_plan_usecase.dart';
import '../../../calendar/domain/entities/event.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../projects/domain/entities/project.dart';

class AgentNotifier extends ChangeNotifier {
  final OrchestrateWeekUseCase orchestrateWeekUseCase;
  final ExecuteAgentPlanUseCase executeAgentPlanUseCase;

  WeeklyAgentPlan? _activePlan;
  bool _isAnalyzing = false;
  bool _isExecuting = false;
  String? _statusMessage;
  AgentExecutionResult? _lastExecutionResult;

  AgentNotifier({
    required this.orchestrateWeekUseCase,
    required this.executeAgentPlanUseCase,
  });

  WeeklyAgentPlan? get activePlan => _activePlan;
  bool get isAnalyzing => _isAnalyzing;
  bool get isExecuting => _isExecuting;
  String? get statusMessage => _statusMessage;
  AgentExecutionResult? get lastExecutionResult => _lastExecutionResult;

  Future<void> generatePlan({
    required List<Event> events,
    required List<Task> pendingTasks,
    required List<Project> projects,
  }) async {
    _isAnalyzing = true;
    _statusMessage = 'Analizando eventos, tareas y proyectos...';
    _lastExecutionResult = null;
    notifyListeners();

    // Pequeño delay de 400ms para permitir una transición visual agradable
    await Future.delayed(const Duration(milliseconds: 400));

    try {
      _activePlan = orchestrateWeekUseCase(
        events: events,
        pendingTasks: pendingTasks,
        projects: projects,
      );
      _statusMessage = null;
    } catch (e) {
      _statusMessage = 'Error al generar la propuesta: $e';
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  void toggleProposal(String proposalId) {
    if (_activePlan == null) return;
    final updatedList = _activePlan!.proposals.map((p) {
      if (p.id == proposalId) {
        return p.copyWith(isApproved: !p.isApproved);
      }
      return p;
    }).toList();

    _activePlan = _activePlan!.copyWith(proposals: updatedList);
    notifyListeners();
  }

  void setAllApproved(bool approved) {
    if (_activePlan == null) return;
    final updatedList = _activePlan!.proposals.map((p) {
      return p.copyWith(isApproved: approved);
    }).toList();

    _activePlan = _activePlan!.copyWith(proposals: updatedList);
    notifyListeners();
  }

  Future<bool> executeApprovedPlan() async {
    if (_activePlan == null) return false;

    _isExecuting = true;
    _statusMessage = 'Aplicando cambios aprobados...';
    notifyListeners();

    try {
      final result = await executeAgentPlanUseCase(plan: _activePlan!);
      _lastExecutionResult = result;
      _activePlan = _activePlan!.copyWith(isExecuted: true);
      _statusMessage = result.summary;
      _isExecuting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _statusMessage = 'Error al ejecutar: $e';
      _isExecuting = false;
      notifyListeners();
      return false;
    }
  }

  void resetPlan() {
    _activePlan = null;
    _lastExecutionResult = null;
    _statusMessage = null;
    notifyListeners();
  }
}
