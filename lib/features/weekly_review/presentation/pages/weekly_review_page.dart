import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ana_app/features/tasks/presentation/notifiers/task_notifier.dart';
import 'package:ana_app/features/finances/presentation/notifiers/finances_notifier.dart';
import 'package:ana_app/features/shopping/presentation/notifiers/shopping_notifier.dart';
import 'package:ana_app/features/projects/presentation/notifiers/project_notifier.dart';
import 'package:ana_app/features/focus/presentation/notifiers/focus_notifier.dart';
import '../../domain/usecases/generate_weekly_review_usecase.dart';
import '../widgets/weekly_metric_card.dart';
import '../widgets/stagnant_task_card.dart';

class WeeklyReviewPage extends StatefulWidget {
  const WeeklyReviewPage({super.key});

  @override
  State<WeeklyReviewPage> createState() => _WeeklyReviewPageState();
}

class _WeeklyReviewPageState extends State<WeeklyReviewPage> {
  final Set<String> _ignoredTaskIds = {};
  final GenerateWeeklyReviewUseCase _generateUseCase = GenerateWeeklyReviewUseCase();
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage("es-ES");
      await _tts.setSpeechRate(0.9);
      await _tts.setVolume(1.0);
    } catch (_) {}
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speakSummary(String text) async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await _tts.stop();
      await _tts.speak(text);
      setState(() => _isSpeaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskNotifier = context.watch<TaskNotifier>();
    final financesNotifier = context.watch<FinancesNotifier>();
    final shoppingNotifier = context.watch<ShoppingNotifier>();
    final projectNotifier = context.watch<ProjectNotifier>();
    final focusNotifier = context.watch<FocusNotifier>();

    final allShopping = [
      ...shoppingNotifier.pendingItems,
      ...shoppingNotifier.purchasedItems,
    ];

    final summary = _generateUseCase.call(
      tasks: taskNotifier.tasks,
      financeEntries: financesNotifier.entries,
      shoppingItems: allShopping,
      projects: projectNotifier.projects,
      focusSessions: focusNotifier.recentSessions,
    );

    final visibleStagnant = summary.stagnantTasks
        .where((t) => !_ignoredTaskIds.contains(t.id))
        .toList();

    final dateRangeStr =
        '${DateFormat('d MMM', 'es_ES').format(summary.startDate)} - ${DateFormat('d MMM', 'es_ES').format(summary.endDate)}';

    final briefingSpokenText = 'Resumen de tu semana. Has completado ${summary.completedTasksCount} tareas y tienes ${summary.pendingTasksCount} pendientes. '
        'Has realizado ${summary.purchasedItemsCount} compras y registrado ${summary.totalExpenses.toStringAsFixed(0)} euros de gasto. '
        'Tienes ${summary.activeProjectsCount} proyectos activos y acumulaste ${summary.focusMinutes} minutos de enfoque.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Revisión Semanal'),
        actions: [
          IconButton(
            icon: Icon(
              _isSpeaking ? Icons.volume_up : Icons.volume_mute_outlined,
              color: _isSpeaking ? Colors.indigo : Colors.grey,
            ),
            tooltip: _isSpeaking ? 'Detener locución' : 'Escuchar resumen',
            onPressed: () => _speakSummary(briefingSpokenText),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Banner de rango de fechas
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade600, Colors.indigo.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.date_range, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tu Semana en Ana',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        dateRangeStr,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Métricas principales
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: [
              WeeklyMetricCard(
                icon: Icons.checklist_rounded,
                color: Colors.indigo,
                value: '${summary.completedTasksCount}',
                label: 'Tareas completadas',
                subtitle: '${summary.pendingTasksCount} pendientes',
              ),
              WeeklyMetricCard(
                icon: Icons.shopping_bag_outlined,
                color: Colors.orange,
                value: '${summary.purchasedItemsCount}',
                label: 'Compras realizadas',
              ),
              WeeklyMetricCard(
                icon: Icons.account_balance_wallet_outlined,
                color: Colors.teal,
                value: '${summary.totalExpenses.toStringAsFixed(2)} €',
                label: 'Gastos de la semana',
              ),
              WeeklyMetricCard(
                icon: Icons.folder_outlined,
                color: Colors.deepPurple,
                value: '${summary.activeProjectsCount}',
                label: 'Proyectos activos',
              ),
              WeeklyMetricCard(
                icon: Icons.timer_outlined,
                color: Colors.deepOrange,
                value: '${summary.focusMinutes} min',
                label: 'Tiempo en Focus',
              ),
              WeeklyMetricCard(
                icon: Icons.spa_outlined,
                color: Colors.teal.shade700,
                value: 'Bienestar',
                label: 'Espacio H.A.B.L.A.',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Sección de tareas que llevan tiempo esperando (Stagnant tasks)
          Row(
            children: [
              const Icon(Icons.history, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Text(
                'Tareas que llevan tiempo esperando',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tareas pendientes desde hace más de 7 días. Puedes reprogramarlas para hoy, eliminarlas o mantenerlas.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),

          if (visibleStagnant.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Todo al día!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade900,
                          ),
                        ),
                        Text(
                          'No tienes tareas estancadas esta semana. Tu flujo de trabajo va a buen ritmo.',
                          style: TextStyle(fontSize: 12, color: Colors.green.shade800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            ...visibleStagnant.map((task) {
              return StagnantTaskCard(
                task: task,
                onReschedule: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final updated = task.copyWith(createdAt: DateTime.now());
                  await taskNotifier.updateTask(updated);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Tarea "${task.title}" reprogramada para hoy.'),
                      backgroundColor: Colors.amber.shade800,
                    ),
                  );
                },
                onDelete: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await taskNotifier.deleteTask(task.id);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Tarea "${task.title}" eliminada.'),
                      backgroundColor: Colors.red.shade700,
                    ),
                  );
                },
                onIgnore: () {
                  setState(() {
                    _ignoredTaskIds.add(task.id);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tarea mantenida en su estado actual.'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              );
            }),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
