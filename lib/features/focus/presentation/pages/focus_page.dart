import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/focus_notifier.dart';
import '../widgets/focus_progress_road.dart';
import '../widgets/task_picker_sheet.dart';

class FocusPage extends StatefulWidget {
  final String? initialTask;

  const FocusPage({super.key, this.initialTask});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeArg = ModalRoute.of(context)?.settings.arguments as String?;
      final targetTask = widget.initialTask ?? routeArg;
      if (targetTask != null && targetTask.isNotEmpty) {
        final notifier = context.read<FocusNotifier>();
        if (notifier.status == FocusTimerStatus.idle) {
          notifier.startSession(taskTitle: targetTask, minutes: 25);
        }
      }
    });
  }

  void _showCompletionDialog(BuildContext context, FocusNotifier notifier) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('🏆', style: TextStyle(fontSize: 28)),
            SizedBox(width: 8),
            Text('¡Bloque Completado!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Has completado tu sesión de enfoque en "${notifier.currentTaskTitle}".',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: const Row(
                children: [
                  Icon(Icons.stars, color: Colors.amber),
                  SizedBox(width: 8),
                  Text(
                    '+25 puntos ganados',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tu mente necesita asimilar lo aprendido. ¿Quieres tomar 5 minutos de descanso?',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              notifier.reset(minutes: 25, mode: FocusModeType.focus);
            },
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.coffee),
            label: const Text('Descanso (5 min)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              notifier.startSession(
                taskTitle: 'Descanso reparador',
                minutes: 5,
                mode: FocusModeType.shortBreak,
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<FocusNotifier>();
    final theme = Theme.of(context);

    if (notifier.status == FocusTimerStatus.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showCompletionDialog(context, notifier);
      });
    }

    final isBreak = notifier.mode != FocusModeType.focus;
    final primaryColor = isBreak ? Colors.teal : Colors.deepOrange;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isBreak ? '☕ Modo Descanso' : '⏱️ Modo Focus'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              notifier.ttsEnabled ? Icons.volume_up : Icons.volume_off,
              color: notifier.ttsEnabled ? primaryColor : Colors.grey,
            ),
            tooltip: notifier.ttsEnabled ? 'Voz activada' : 'Voz desactivada',
            onPressed: notifier.toggleTts,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),

            // Selector de objetivo / Tarea activa
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: InkWell(
                onTap: notifier.status == FocusTimerStatus.running
                    ? null
                    : () async {
                        final chosen = await TaskPickerSheet.show(
                          context,
                          notifier.currentTaskTitle,
                        );
                        if (chosen != null && chosen.isNotEmpty) {
                          notifier.startSession(
                            taskTitle: chosen,
                            minutes: notifier.totalDurationSeconds ~/ 60,
                            mode: notifier.mode,
                          );
                        }
                      },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.track_changes, color: primaryColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Objetivo actual:',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            ),
                            Text(
                              notifier.currentTaskTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      if (notifier.status != FocusTimerStatus.running)
                        Icon(Icons.edit_outlined, size: 16, color: primaryColor),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Selector de modos rápidos de duración
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildModeChip(
                  label: '25 min',
                  icon: '🎯',
                  isSelected: notifier.mode == FocusModeType.focus && (notifier.totalDurationSeconds == 25 * 60),
                  onTap: () => notifier.reset(minutes: 25, mode: FocusModeType.focus),
                  color: Colors.deepOrange,
                ),
                const SizedBox(width: 8),
                _buildModeChip(
                  label: '50 min',
                  icon: '🚀',
                  isSelected: notifier.mode == FocusModeType.focus && (notifier.totalDurationSeconds == 50 * 60),
                  onTap: () => notifier.reset(minutes: 50, mode: FocusModeType.focus),
                  color: Colors.deepOrange,
                ),
                const SizedBox(width: 8),
                _buildModeChip(
                  label: '5 min',
                  icon: '☕',
                  isSelected: notifier.mode == FocusModeType.shortBreak,
                  onTap: () => notifier.reset(minutes: 5, mode: FocusModeType.shortBreak),
                  color: Colors.teal,
                ),
                const SizedBox(width: 8),
                _buildModeChip(
                  label: '15 min',
                  icon: '🌿',
                  isSelected: notifier.mode == FocusModeType.longBreak,
                  onTap: () => notifier.reset(minutes: 15, mode: FocusModeType.longBreak),
                  color: Colors.teal,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Reloj circular con cuenta regresiva
            Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Anillo exterior de fondo
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: 1.0,
                        strokeWidth: 10,
                        color: Colors.grey.shade200,
                      ),
                    ),
                    // Anillo de progreso animado
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: notifier.progressRatio,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        color: primaryColor,
                      ),
                    ),
                    // Tiempo restante
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          notifier.formattedTime,
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: Colors.grey.shade900,
                          ),
                        ),
                        Text(
                          isBreak ? 'Descanso' : 'Enfoque profundo',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Carretera / Camino con el coche animado (Roadmap requirement)
            FocusProgressRoad(
              progress: notifier.progressRatio,
              points: notifier.totalDurationSeconds ~/ 60,
            ),

            const SizedBox(height: 16),

            // Botones de acción (Play, Pause, Stop)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (notifier.status == FocusTimerStatus.idle || notifier.status == FocusTimerStatus.completed)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text('Comenzar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 3,
                    ),
                    onPressed: () {
                      notifier.startSession(
                        minutes: notifier.totalDurationSeconds ~/ 60,
                        mode: notifier.mode,
                      );
                    },
                  )
                else ...[
                  if (notifier.status == FocusTimerStatus.running)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.pause_rounded, size: 26),
                      label: const Text('Pausar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: notifier.pause,
                    )
                  else if (notifier.status == FocusTimerStatus.paused)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.play_arrow_rounded, size: 26),
                      label: const Text('Reanudar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: notifier.resume,
                    ),
                  const SizedBox(width: 14),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.stop_rounded, size: 24),
                    label: const Text('Reiniciar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: notifier.stop,
                  ),
                ],
              ],
            ),

            const SizedBox(height: 28),

            // Estadísticas resumidas de Focus
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('⏱️ Hoy', '${notifier.stats.todayFocusMinutes} min'),
                    _buildStatItem('🏆 Puntos', '${notifier.stats.totalPoints} pts'),
                    _buildStatItem('🔥 Racha', '${notifier.stats.currentStreakDays} d'),
                    _buildStatItem('🚗 Bloques', '${notifier.stats.totalSessions}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required String icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
      selected: isSelected,
      selectedColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? color : Colors.grey.shade700,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildStatItem(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}
