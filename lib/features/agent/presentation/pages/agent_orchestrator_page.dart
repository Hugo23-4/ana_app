import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/agent_notifier.dart';
import '../../domain/entities/agent_action_proposal.dart';
import '../../../calendar/presentation/notifiers/calendar_notifier.dart';
import '../../../tasks/presentation/notifiers/task_notifier.dart';
import '../../../projects/presentation/notifiers/project_notifier.dart';

class AgentOrchestratorPage extends StatefulWidget {
  const AgentOrchestratorPage({super.key});

  @override
  State<AgentOrchestratorPage> createState() => _AgentOrchestratorPageState();
}

class _AgentOrchestratorPageState extends State<AgentOrchestratorPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runAnalysis();
    });
  }

  void _runAnalysis() {
    final calendarNotifier = context.read<CalendarNotifier>();
    final taskNotifier = context.read<TaskNotifier>();
    final projectNotifier = context.read<ProjectNotifier>();

    context.read<AgentNotifier>().generatePlan(
          events: calendarNotifier.events,
          pendingTasks: taskNotifier.tasks,
          projects: projectNotifier.projects,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final agentNotifier = context.watch<AgentNotifier>();
    final plan = agentNotifier.activePlan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modo Agente • Tu Semana'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reanalizar semana',
            onPressed: agentNotifier.isAnalyzing ? null : _runAnalysis,
          ),
        ],
      ),
      body: agentNotifier.isAnalyzing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.indigo.shade400, Colors.deepPurple.shade600],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Ana está orquestando tu semana...',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Detectando conflictos de horario, pausas y afinidad de proyectos',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : plan == null
              ? Center(
                  child: ElevatedButton.icon(
                    onPressed: _runAnalysis,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Iniciar orquestación de la semana'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    // Banner de estado
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF222538), const Color(0xFF181A26)]
                              : [const Color(0xFFF8FAFF), const Color(0xFFEEF2FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.indigo.withValues(alpha: isDark ? 0.35 : 0.15),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.indigo.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.psychology_rounded, color: Colors.indigo, size: 24),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Diagnóstico Inteligente',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Text(
                                      'Control total: Nada se altera sin tu confirmación',
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            plan.overview,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Métricas
                          Row(
                            children: [
                              _metricBadge(
                                context,
                                icon: Icons.warning_amber_rounded,
                                label: 'Conflictos',
                                count: plan.conflictsDetected,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              _metricBadge(
                                context,
                                icon: Icons.shuffle_rounded,
                                label: 'Reubicaciones',
                                count: plan.tasksRebalanced,
                                color: Colors.indigo,
                              ),
                              const SizedBox(width: 8),
                              _metricBadge(
                                context,
                                icon: Icons.check_circle_outline_rounded,
                                label: 'Aprobadas',
                                count: plan.approvedCount,
                                color: Colors.teal,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Encabezado de propuestas con selector masivo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Propuestas de Optimización (${plan.proposals.length})',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => agentNotifier.setAllApproved(true),
                              child: const Text('Aprobar todas', style: TextStyle(fontSize: 11)),
                            ),
                            TextButton(
                              onPressed: () => agentNotifier.setAllApproved(false),
                              child: const Text('Desmarcar', style: TextStyle(fontSize: 11)),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    if (plan.proposals.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF222430) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text('No hay propuestas pendientes para esta semana.'),
                        ),
                      )
                    else
                      ...plan.proposals.map((proposal) => _buildProposalCard(context, proposal)),

                    const SizedBox(height: 80),
                  ],
                ),
      bottomSheet: plan != null && !plan.isExecuted && plan.proposals.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2130) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: agentNotifier.isExecuting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(
                      'Confirmar y aplicar (${plan.approvedCount} aprobadas)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: plan.approvedCount == 0 || agentNotifier.isExecuting
                        ? null
                        : () async {
                            final ok = await agentNotifier.executeApprovedPlan();
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✨ Semana optimizada con éxito.'),
                                  backgroundColor: Colors.teal,
                                ),
                              );
                            }
                          },
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _metricBadge(BuildContext context, {
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProposalCard(BuildContext context, AgentActionProposal proposal) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final agentNotifier = context.read<AgentNotifier>();

    Color accentColor = Colors.indigo;
    IconData typeIcon = Icons.tune_rounded;
    if (proposal.type == AgentActionType.resolveEventConflict) {
      accentColor = Colors.orange;
      typeIcon = Icons.warning_amber_rounded;
    } else if (proposal.type == AgentActionType.insertRestBreak) {
      accentColor = Colors.teal;
      typeIcon = Icons.spa_rounded;
    } else if (proposal.type == AgentActionType.clusterTasksByProject) {
      accentColor = Colors.purple;
      typeIcon = Icons.folder_special_rounded;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: proposal.isApproved
              ? accentColor.withValues(alpha: isDark ? 0.35 : 0.25)
              : Colors.grey.withValues(alpha: 0.2),
          width: proposal.isApproved ? 1.5 : 1,
        ),
      ),
      color: isDark ? const Color(0xFF222430) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(typeIcon, color: accentColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        proposal.typeLabel,
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Switch(
                  value: proposal.isApproved,
                  activeThumbColor: accentColor,
                  onChanged: (_) => agentNotifier.toggleProposal(proposal.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              proposal.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, size: 14, color: Colors.amber.shade700),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    proposal.rationale,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  if (proposal.originalSlot != null) ...[
                    Expanded(
                      child: Text(
                        proposal.originalSlot!,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.grey),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      proposal.proposedSlot,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
