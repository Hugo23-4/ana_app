import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/voice_recognition_service.dart';
import '../../../../core/widgets/voice_wave_widget.dart';
import '../../domain/entities/user_intent.dart';
import '../notifiers/assistant_notifier.dart';
import 'action_proposal_card.dart';

class QuickCaptureSheet extends StatefulWidget {
  final String? initialText;
  const QuickCaptureSheet({super.key, this.initialText});

  static Future<void> show(BuildContext context, {String? initialText}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickCaptureSheet(initialText: initialText),
    );
  }

  @override
  State<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends State<QuickCaptureSheet> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isListening = false;
  VoiceRecognitionService? _voiceService;

  VoiceRecognitionService _getVoiceService() {
    return _voiceService ??= VoiceRecognitionService();
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
    if (widget.initialText != null && widget.initialText!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final notifier = context.read<AssistantNotifier>();
          notifier.processInput(widget.initialText!.trim());
        }
      });
    }
  }

  @override
  void dispose() {
    _voiceService?.cancelListening();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceDictation() async {
    final service = _getVoiceService();
    if (_isListening) {
      await service.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final available = await service.initialize(
      onStatus: (status) {
        if (status == 'notListening' || status == 'done') {
          if (mounted && _isListening) {
            setState(() => _isListening = false);
          }
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Micrófono: $err'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Micrófono no disponible en este dispositivo.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _isListening = true);

    await service.startListening(
      mode: VoiceRecognitionMode.command,
      onResult: (words, isFinal) {
        if (!mounted) return;
        setState(() {
          _controller.text = words;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: words.length),
          );
        });
        if (isFinal) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  void _submit(AssistantNotifier notifier) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    notifier.processInput(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notifier = context.watch<AssistantNotifier>();
    final proposals = notifier.proposals;
    final selectedCount = proposals.where((p) => p.isSelected).length;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 16,
        left: 20,
        right: 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E24) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Text('🎙️', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cuéntaselo a Ana',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Tareas, compras, eventos, notas, gastos o recordatorios',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (proposals.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear_all),
                  tooltip: 'Limpiar todo',
                  onPressed: () => notifier.clearProposals(),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Input field con botón enviar
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A32) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isListening
                    ? Colors.redAccent
                    : (notifier.isProcessing ? Colors.indigo : Colors.grey.withValues(alpha: 0.2)),
                width: _isListening ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.redAccent : Colors.indigo,
                  ),
                  tooltip: _isListening ? 'Detener dictado' : 'Hablar con Ana',
                  onPressed: _toggleVoiceDictation,
                ),
                if (_isListening)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: VoiceWaveBars(
                      soundLevel: _getVoiceService().soundLevelNotifier,
                      color: Colors.redAccent,
                      height: 18,
                      width: 28,
                    ),
                  ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: _isListening
                          ? 'Escuchando tu voz...'
                          : 'Ej. "El jueves llevar cámara al taller y comprar batería"',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: _isListening ? Colors.redAccent : Colors.grey,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                    ),
                    onSubmitted: (_) => _submit(notifier),
                  ),
                ),
                if (notifier.isProcessing)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded, color: Colors.indigo),
                    onPressed: () => _submit(notifier),
                  ),
              ],
            ),
          ),

          // Chips de sugerencia rápida si no hay propuestas
          if (proposals.isEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'O prueba un ejemplo en lenguaje natural:',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _exampleChip(
                    'Llevar cámara al taller el jueves y comprar batería',
                    notifier,
                  ),
                  const SizedBox(width: 8),
                  _exampleChip(
                    'Recuérdame llamar al médico mañana a las 8',
                    notifier,
                  ),
                  const SizedBox(width: 8),
                  _exampleChip(
                    'Gasto de 35€ en cena con amigos',
                    notifier,
                  ),
                  const SizedBox(width: 8),
                  _exampleChip(
                    'Comprar 2 litros de leche y huevos',
                    notifier,
                  ),
                  const SizedBox(width: 8),
                  _exampleChip(
                    'Ana, organiza mi semana',
                    notifier,
                  ),
                  const SizedBox(width: 8),
                  _exampleChip(
                    'Planifica mi día',
                    notifier,
                  ),
                ],
              ),
            ),
          ],

          // Lista de propuestas generadas
          if (proposals.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Propuestas organizadas (${proposals.length})',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '$selectedCount seleccionadas',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: proposals.length,
                itemBuilder: (itemCtx, index) {
                  final p = proposals[index];
                  return ActionProposalCard(
                    proposal: p,
                    onToggleSelect: () => notifier.toggleProposalSelection(p.id),
                    onConfirm: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      final ok = await notifier.confirmProposal(p);
                      if (ok && mounted) {
                        if (p.type == UserIntentType.organizeWeek) {
                          navigator.pop();
                          navigator.pushNamed('/modo-agente');
                          return;
                        } else if (p.type == UserIntentType.planDay) {
                          navigator.pop();
                          navigator.pushNamed('/plan-my-day');
                          return;
                        }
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
                      final navigator = Navigator.of(context);
                      final count = await notifier.confirmAllSelected();
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('$count acciones añadidas con éxito.'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        navigator.pop();
                      }
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _exampleChip(String text, AssistantNotifier notifier) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      backgroundColor: Colors.indigo.withValues(alpha: 0.05),
      side: BorderSide(color: Colors.indigo.withValues(alpha: 0.15)),
      onPressed: () {
        _controller.text = text;
        _submit(notifier);
      },
    );
  }
}
