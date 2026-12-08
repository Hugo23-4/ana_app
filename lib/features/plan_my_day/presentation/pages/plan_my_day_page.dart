import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:ana_app/features/calendar/presentation/notifiers/calendar_notifier.dart';
import 'package:ana_app/features/tasks/presentation/notifiers/task_notifier.dart';
import '../../domain/entities/day_plan_proposal.dart';
import '../../domain/usecases/generate_day_plan_usecase.dart';
import '../widgets/day_schedule_timeline.dart';

class PlanMyDayPage extends StatefulWidget {
  final String? initialPrompt;

  const PlanMyDayPage({super.key, this.initialPrompt});

  @override
  State<PlanMyDayPage> createState() => _PlanMyDayPageState();
}

class _PlanMyDayPageState extends State<PlanMyDayPage> {
  late final TextEditingController _promptController;
  final GenerateDayPlanUseCase _generateUseCase = GenerateDayPlanUseCase();
  final FlutterTts _tts = FlutterTts();

  DayPlanProposal? _currentProposal;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _promptController = TextEditingController(text: widget.initialPrompt ?? '');
    _initTts();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeArg = ModalRoute.of(context)?.settings.arguments as String?;
      if (routeArg != null && routeArg.isNotEmpty && _promptController.text.isEmpty) {
        _promptController.text = routeArg;
      }
      _generatePlan();
    });
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage("es-ES");
      await _tts.setSpeechRate(0.88);
      await _tts.setVolume(1.0);
    } catch (_) {}
  }

  @override
  void dispose() {
    _promptController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _generatePlan() {
    final calendarNotifier = context.read<CalendarNotifier>();
    final taskNotifier = context.read<TaskNotifier>();

    final proposal = _generateUseCase.call(
      existingEvents: calendarNotifier.events,
      pendingTasks: taskNotifier.tasks,
      userPrompt: _promptController.text.trim(),
    );

    setState(() {
      _currentProposal = proposal;
    });
  }

  Future<void> _speakProposal() async {
    final proposal = _currentProposal;
    if (proposal == null) return;

    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await _tts.stop();

      final buffer = StringBuffer('Te propongo la siguiente organización para hoy: ');
      for (final b in proposal.blocks) {
        final time = '${b.startTime.hour.toString().padLeft(2, '0')}:${b.startTime.minute.toString().padLeft(2, '0')}';
        if (b.isBreak) {
          buffer.write('A las $time, un descanso de 20 minutos. ');
        } else {
          buffer.write('A las $time, ${b.title}. ');
        }
      }

      await _tts.speak(buffer.toString());
      setState(() => _isSpeaking = false);
    }
  }

  Future<void> _addToCalendar(BuildContext context, DayPlanProposal proposal) async {
    final calendarNotifier = context.read<CalendarNotifier>();
    final messenger = ScaffoldMessenger.of(context);

    int addedCount = 0;
    for (final b in proposal.blocks) {
      // Solo agregar bloques de tareas que no sean eventos fijos ni descansos
      if (!b.isBreak && !b.isFixedEvent) {
        calendarNotifier.addEvent(
          b.title,
          'Bloque planificado en Plan My Day (${b.timeFormatted})',
          b.startTime,
        );
        addedCount++;
      }
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text('$addedCount bloques añadidos a tu calendario.'),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final proposal = _currentProposal;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('📅 Plan My Day', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(width: 6),
            Text('✨', style: TextStyle(fontSize: 16)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSpeaking ? Icons.volume_up : Icons.volume_mute_outlined,
              color: _isSpeaking ? Colors.indigo : Colors.grey,
            ),
            tooltip: _isSpeaking ? 'Detener voz' : 'Escuchar propuesta hablada',
            onPressed: _speakProposal,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Banner explicativo Smart Scheduling
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade700, Colors.indigo.shade900],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Smart Scheduling',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Cuéntale a Ana lo que tienes que hacer. Generará una propuesta por bloques realistas respetando tus eventos y descansos.',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Campo de entrada libre
          TextField(
            controller: _promptController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Ej. Tengo que estudiar, hacer la compra, entrenar y terminar el proyecto...',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Chips de sugerencia rápida
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPromptChip('Usar mis tareas pendientes', () {
                  _promptController.clear();
                  _generatePlan();
                }),
                const SizedBox(width: 8),
                _buildPromptChip('Estudiar, comprar y entrenar', () {
                  _promptController.text = 'Tengo que estudiar, hacer la compra y entrenar';
                  _generatePlan();
                }),
                const SizedBox(width: 8),
                _buildPromptChip('Trabajo profundo y descanso', () {
                  _promptController.text = 'Terminar informe urgente y responder correos';
                  _generatePlan();
                }),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Botón de recalcular / generar
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Calcular Propuesta de Horario'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _generatePlan,
          ),

          const SizedBox(height: 20),

          // Resumen de bloques generados
          if (proposal != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.indigo.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.indigo, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      proposal.summary,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.indigo.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Timeline de bloques
            DayScheduleTimeline(blocks: proposal.blocks),

            const SizedBox(height: 16),

            // Botones de acción (Añadir a calendario o Iniciar Focus)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: const Text('Fijar en Calendario', style: TextStyle(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _addToCalendar(context, proposal),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.timer_outlined, size: 16),
                    label: const Text('Empezar Focus', style: TextStyle(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepOrange,
                      side: const BorderSide(color: Colors.deepOrange),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      final firstTask = proposal.blocks
                          .firstWhere((b) => !b.isBreak && !b.isFixedEvent,
                              orElse: () => proposal.blocks.first)
                          .title;
                      Navigator.pushNamed(context, '/focus', arguments: firstTask);
                    },
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPromptChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
      backgroundColor: Colors.grey.shade100,
    );
  }
}
