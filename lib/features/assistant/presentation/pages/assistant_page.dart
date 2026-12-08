import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/voice_recognition_service.dart';
import '../../../../core/services/speech_text_sanitizer.dart';
import '../../../../core/widgets/voice_wave_widget.dart';
import '../notifiers/assistant_notifier.dart';
import '../widgets/action_proposal_card.dart';
import 'assistant_settings_page.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  bool _isListening = false;
  String _recognizedText = '';
  bool _isPushToTalk = true;
  final TextEditingController _textController = TextEditingController();
  VoiceRecognitionService? _voiceService;

  VoiceRecognitionService _getVoiceService() {
    return _voiceService ??= VoiceRecognitionService();
  }

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _voiceService?.cancelListening();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isPushToTalk = prefs.getBool('assistant_mode_push') ?? true;
    });
  }

  Future<void> _startListening() async {
    final service = _getVoiceService();
    final available = await service.initialize(
      onStatus: (status) {
        if (status == 'notListening' || status == 'done') {
          if (mounted && _isListening) {
            _stopListening();
          }
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _isListening = false;
            _recognizedText = 'Error de voz: $err';
          });
        }
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Micrófono o reconocimiento de voz no disponible.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() {
      _isListening = true;
      _recognizedText = 'Escuchando...';
    });

    await service.startListening(
      mode: VoiceRecognitionMode.command,
      onResult: (words, isFinal) {
        if (!mounted) return;
        setState(() {
          _recognizedText = words;
        });
        if (isFinal && words.trim().isNotEmpty) {
          _stopListening();
          _handleCommand(words);
        }
      },
    );
  }

  Future<void> _stopListening() async {
    final service = _getVoiceService();
    await service.stopListening();
    if (!mounted) return;
    setState(() {
      _isListening = false;
    });
    if (_recognizedText.isNotEmpty && _recognizedText != 'Escuchando...') {
      _handleCommand(_recognizedText);
    }
  }

  void _onMicButtonPressed() {
    if (_isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  void _handleCommand(String command) {
    final cmd = command.trim();
    if (cmd.isEmpty) return;

    final cmdLower = cmd.toLowerCase();
    setState(() {
      _recognizedText = cmd;
    });

    final notifier = context.read<AssistantNotifier>();
    final proposals = notifier.proposals;

    // Si hay propuestas activas y el usuario dice una confirmación o rechazo por voz
    if (proposals.isNotEmpty) {
      if (SpeechTextSanitizer.isAffirmative(cmd)) {
        notifier.confirmAllSelected().then((count) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$count acciones confirmadas por voz')),
            );
          }
        });
        return;
      } else if (SpeechTextSanitizer.isNegative(cmd)) {
        notifier.clearProposals();
        notifier.speak("Propuestas canceladas.");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Acciones descartadas')),
          );
        }
        return;
      }
    }

    // Comandos directos de navegación inteligente
    if (cmdLower.contains('organiza mi semana') || cmdLower.contains('organizar semana') || cmdLower.contains('modo agente')) {
      notifier.speak("Abriendo el orquestador semanal");
      Navigator.pushNamed(context, '/modo-agente');
      return;
    } else if (cmdLower.contains('planifica mi día') || cmdLower.contains('planificar día') || cmdLower.contains('organizar día')) {
      notifier.speak("Abriendo planificación del día");
      Navigator.pushNamed(context, '/plan-my-day');
      return;
    } else if (cmdLower.contains('habla') || cmdLower.contains('desahogarme') || cmdLower.contains('desahogo')) {
      notifier.speak("Abriendo H.A.B.L.A.");
      Navigator.pushNamed(context, '/habla');
      return;
    } else if (cmdLower.contains('focus') || cmdLower.contains('concentrarme') || cmdLower.contains('concentración')) {
      notifier.speak("Abriendo modo focus");
      Navigator.pushNamed(context, '/focus');
      return;
    } else if (cmdLower.contains('revisión semanal') || cmdLower.contains('balance semanal')) {
      notifier.speak("Abriendo revisión semanal");
      Navigator.pushNamed(context, '/revision-semanal');
      return;
    } else if (cmdLower.contains('proyectos') || cmdLower.contains('mis proyectos')) {
      notifier.speak("Abriendo tus proyectos");
      Navigator.pushNamed(context, '/proyectos');
      return;
    } else if (cmdLower.contains('automatizaciones') || cmdLower.contains('reglas')) {
      notifier.speak("Abriendo tus automatizaciones");
      Navigator.pushNamed(context, '/automatizaciones');
      return;
    } else if (cmdLower == 'mostrar tareas' || cmdLower == 'ver tareas' || cmdLower == 'abrir tareas') {
      notifier.speak("Abriendo tu lista de tareas");
      Navigator.pushNamed(context, '/tareas');
    } else if (cmdLower == 'abrir calendario' || cmdLower == 'ver calendario') {
      notifier.speak("Abriendo el calendario");
      Navigator.pushNamed(context, '/calendario');
    } else if (cmdLower == 'abrir compras' || cmdLower == 'ver compras') {
      notifier.speak("Abriendo la lista de compras");
      Navigator.pushNamed(context, '/compras');
    } else if (cmdLower == 'abrir finanzas' || cmdLower == 'ver finanzas') {
      notifier.speak("Abriendo tus finanzas");
      Navigator.pushNamed(context, '/finanzas');
    } else if (cmdLower == 'abrir notas' || cmdLower == 'ver notas') {
      notifier.speak("Abriendo tus notas");
      Navigator.pushNamed(context, '/notas');
    } else {
      // Procesamiento a través del Intent Engine y generación de propuestas
      notifier.processInput(cmd);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notifier = context.watch<AssistantNotifier>();
    final proposals = notifier.proposals;
    final selectedCount = proposals.where((p) => p.isSelected).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente Ana'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Ajustes',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AssistantSettingsPage()),
              );
              _loadPreferences();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Panel de estado y transcripción
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF26262E) : Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.indigo.shade100,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _recognizedText.isEmpty ? '¿En qué puedo ayudarte hoy?' : _recognizedText,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.indigo.shade900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_isListening) ...[
                    const SizedBox(height: 10),
                    VoiceWaveBars(
                      soundLevel: _getVoiceService().soundLevelNotifier,
                      color: isDark ? Colors.indigoAccent : Colors.indigo,
                      height: 20,
                      width: 48,
                    ),
                  ],
                  if (notifier.isProcessing) ...[
                    const SizedBox(height: 12),
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                  if (notifier.statusMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      notifier.statusMessage!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.indigo.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Botón Micrófono
            Center(child: _buildMicButton(isDark)),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _isPushToTalk
                    ? 'Mantén pulsado para hablar'
                    : (_isListening ? 'Escuchando... pulsa para parar' : 'Pulsa el micrófono para hablar'),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),

            const SizedBox(height: 24),

            // Entrada de texto rápida
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Cuéntale a Ana lo que necesitas...',
                      hintStyle: const TextStyle(fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onSubmitted: (val) {
                      _handleCommand(val);
                      _textController.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    _handleCommand(_textController.text);
                    _textController.clear();
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Chips con atajos
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ActionChip(
                  label: const Text('✨ Organizar mi semana'),
                  onPressed: () => _handleCommand('organiza mi semana'),
                ),
                ActionChip(
                  label: const Text('☀️ Planificar mi día'),
                  onPressed: () => _handleCommand('planifica mi día'),
                ),
                ActionChip(
                  label: const Text('🧠 H.A.B.L.A.'),
                  onPressed: () => _handleCommand('habla'),
                ),
                ActionChip(
                  label: const Text('🚗 Modo Focus'),
                  onPressed: () => _handleCommand('focus'),
                ),
                ActionChip(
                  label: const Text('📋 Llevar cámara y comprar batería'),
                  onPressed: () => _handleCommand('El jueves llevar la cámara al taller y comprar una batería'),
                ),
                ActionChip(
                  label: const Text('🔔 Recordar llamar médico'),
                  onPressed: () => _handleCommand('Recuérdame llamar al médico mañana a las 8'),
                ),
                ActionChip(
                  label: const Text('🛒 Comprar leche y pan'),
                  onPressed: () => _handleCommand('Comprar 2 cartones de leche y pan'),
                ),
                ActionChip(
                  label: const Text('💰 Gasto 25€ cena'),
                  onPressed: () => _handleCommand('Gasto de 25€ en cena'),
                ),
              ],
            ),

            // Sección de propuestas generadas por Ana
            if (proposals.isNotEmpty) ...[
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Acciones propuestas por Ana (${proposals.length})',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => notifier.clearProposals(),
                    child: const Text('Limpiar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: proposals.length,
                itemBuilder: (itemCtx, index) {
                  final p = proposals[index];
                  return ActionProposalCard(
                    proposal: p,
                    onToggleSelect: () => notifier.toggleProposalSelection(p.id),
                    onConfirm: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await notifier.confirmProposal(p);
                      if (ok && mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('${p.typeLabel} guardada'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    onDismiss: () => notifier.dismissProposal(p),
                  );
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.done_all),
                label: Text(
                  selectedCount > 1
                      ? 'Añadir todas las seleccionadas ($selectedCount)'
                      : 'Añadir a Ana',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: selectedCount == 0
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final count = await notifier.confirmAllSelected();
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('$count acciones añadidas con éxito.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMicButton(bool isDark) {
    final micColor = _isListening
        ? Colors.redAccent
        : (isDark ? Colors.indigo : Colors.indigo.shade400);

    final micWidget = VoiceWaveRipples(
      soundLevel: _getVoiceService().soundLevelNotifier,
      isListening: _isListening,
      rippleColor: micColor,
      child: CircleAvatar(
        radius: 46,
        backgroundColor: micColor,
        child: Icon(
          _isListening ? Icons.mic : Icons.mic_none,
          color: Colors.white,
          size: 44,
        ),
      ),
    );

    if (_isPushToTalk) {
      return GestureDetector(
        onTapDown: (_) => _startListening(),
        onTapUp: (_) => _stopListening(),
        child: micWidget,
      );
    } else {
      return GestureDetector(
        onTap: _onMicButtonPressed,
        child: micWidget,
      );
    }
  }
}
