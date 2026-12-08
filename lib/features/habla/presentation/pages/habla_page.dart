import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/secure_vault_service.dart';
import '../notifiers/habla_notifier.dart';
import '../widgets/emotional_safety_banner.dart';
import '../widgets/check_in_selector.dart';
import '../widgets/habla_mode_chips.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/talk_message.dart';
import '../../../assistant/presentation/widgets/quick_capture_sheet.dart';
import '../../../../core/services/voice_recognition_service.dart';
import '../../../../core/widgets/voice_wave_widget.dart';
import 'habla_journal_page.dart';
import 'professional_help_page.dart';
import 'emotional_insights_page.dart';


class HablaPage extends StatefulWidget {
  const HablaPage({super.key});

  @override
  State<HablaPage> createState() => _HablaPageState();
}

class _HablaPageState extends State<HablaPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isVoiceListening = false;
  VoiceRecognitionService? _voiceService;

  VoiceRecognitionService _getVoiceService() {
    return _voiceService ??= VoiceRecognitionService();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = context.read<HablaNotifier>();
      if (notifier.activeSession == null) {
        notifier.startNewSession(mode: 'desahogo');
      }
    });
  }

  @override
  void dispose() {
    _voiceService?.cancelListening();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceInput() async {
    final service = _getVoiceService();
    if (_isVoiceListening) {
      await service.stopListening();
      if (mounted) setState(() => _isVoiceListening = false);
      return;
    }

    final available = await service.initialize(
      onStatus: (status) {
        if (status == 'notListening' || status == 'done') {
          if (mounted && _isVoiceListening) {
            setState(() => _isVoiceListening = false);
          }
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() => _isVoiceListening = false);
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

    setState(() => _isVoiceListening = true);

    await service.startListening(
      mode: VoiceRecognitionMode.dictation,
      onResult: (words, isFinal) {
        if (!mounted) return;
        setState(() {
          _textController.text = words;
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: words.length),
          );
        });
        if (isFinal) {
          setState(() => _isVoiceListening = false);
        }
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend(HablaNotifier notifier) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    notifier.sendMessage(text);
    _scrollToBottom();
  }

  void _showJournalDraftDialog(BuildContext context, HablaNotifier notifier) {
    final draft = notifier.generateJournalDraft();

    final feltController = TextEditingController(text: draft.felt);
    final affectedController = TextEditingController(text: draft.affected);
    final understoodController = TextEditingController(text: draft.understood);
    final nextStepsController = TextEditingController(text: draft.nextSteps);
    String selectedMood = draft.mood;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.book_outlined, color: Colors.purple),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Guardar en Diario Emocional',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Ana ha estructurado tus reflexiones. Puedes editarlas antes de guardar.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Estado de ánimo general:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['😄', '🙂', '😐', '😕', '😞', '😣'].map((emoji) {
                      final isSel = selectedMood == emoji;
                      return ChoiceChip(
                        label: Text(emoji, style: const TextStyle(fontSize: 18)),
                        selected: isSel,
                        onSelected: (_) => setModalState(() => selectedMood = emoji),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  _buildJournalField(
                    label: '¿Cómo me he sentido?',
                    controller: feltController,
                    hint: 'Describe cómo te has sentido...',
                  ),
                  const SizedBox(height: 12),
                  _buildJournalField(
                    label: '¿Qué me ha afectado o preocupado?',
                    controller: affectedController,
                    hint: 'Situación o pensamiento desencadenante...',
                  ),
                  const SizedBox(height: 12),
                  _buildJournalField(
                    label: '¿Qué he entendido o aclarado?',
                    controller: understoodController,
                    hint: 'Perspectiva o qué está en mi control...',
                  ),
                  const SizedBox(height: 12),
                  _buildJournalField(
                    label: '¿Qué pequeño paso voy a dar?',
                    controller: nextStepsController,
                    hint: 'Una acción simple de 5-10 min o descansar...',
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => navigator.pop(),
                        child: const Text('Cancelar'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check),
                        label: const Text('Guardar Entrada'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final newEntry = JournalEntry(
                            id: '',
                            userId: draft.userId,
                            date: DateTime.now(),
                            mood: selectedMood,
                            felt: feltController.text.trim(),
                            affected: affectedController.text.trim(),
                            understood: understoodController.text.trim(),
                            nextSteps: nextStepsController.text.trim(),
                            sessionId: draft.sessionId,
                          );

                          try {
                            await notifier.saveJournalEntry(newEntry);
                          } on VaultLockedException catch (e) {
                            // Keep the sheet open so the draft is not lost.
                            messenger.showSnackBar(SnackBar(content: Text(e.toString())));
                            return;
                          }
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Entrada guardada en tu Diario Emocional.'),
                              backgroundColor: Colors.purple,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJournalField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: 2,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
      ],
    );
  }

  void _showSessionHistorySheet(BuildContext context, HablaNotifier notifier) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final sessions = notifier.sessions;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Historial de Sesiones H.A.B.L.A.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_comment_outlined),
                    tooltip: 'Nueva conversación',
                    onPressed: () {
                      Navigator.pop(ctx);
                      notifier.startNewSession(mode: 'desahogo');
                    },
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: sessions.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay conversaciones previas registradas.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: sessions.length,
                        itemBuilder: (context, index) {
                          final s = sessions[index];
                          final dateStr = '${s.startedAt.day}/${s.startedAt.month} ${s.startedAt.hour.toString().padLeft(2, '0')}:${s.startedAt.minute.toString().padLeft(2, '0')}';
                          final mood = s.moodCheckIn ?? '💬';
                          final userMsgs = s.messages.where((m) => m.isUser).toList();
                          final firstMsgText = userMsgs.isNotEmpty ? userMsgs.first.text : 'Conversación H.A.B.L.A.';

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade50,
                              child: Text(mood, style: const TextStyle(fontSize: 18)),
                            ),
                            title: Text(
                              firstMsgText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('$dateStr • Modo: ${s.mode} • ${s.messages.length} mensajes'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => notifier.deleteSession(s.id),
                            ),
                            onTap: () {
                              notifier.loadExistingSession(s);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// §9, §10 spec: Doble confirmación antes de borrar todo el historial.
  void _confirmDeleteAllHistory(BuildContext context, HablaNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_sweep_rounded, color: Colors.red),
            SizedBox(width: 10),
            Text('Borrar todo el historial'),
          ],
        ),
        content: const Text(
          'Se eliminarán permanentemente todas tus sesiones de H.A.B.L.A. '
          'y todas las entradas de tu Diario Emocional.\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await notifier.clearAllHistory();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Historial borrado completamente.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<HablaNotifier>();
    final session = notifier.activeSession;
    final messages = session?.messages ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text(
                  'H.A.B.L.A.',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                SizedBox(width: 6),
                Text('🌱', style: TextStyle(fontSize: 16)),
              ],
            ),
            Text(
              'Acompañamiento, Bienestar y Escucha',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              notifier.ttsEnabled ? Icons.volume_up : Icons.volume_off,
              color: notifier.ttsEnabled ? Colors.teal : Colors.grey,
            ),
            tooltip: notifier.ttsEnabled ? 'Voz activada' : 'Voz desactivada',
            onPressed: notifier.toggleTts,
          ),
          IconButton(
            icon: const Icon(Icons.show_chart_rounded),
            tooltip: 'Mis tendencias emocionales',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EmotionalInsightsPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_outline_rounded),
            tooltip: 'Ayuda profesional',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfessionalHelpPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.book_outlined),
            tooltip: 'Diario Emocional',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HablaJournalPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Historial de sesiones',
            onPressed: () => _showSessionHistorySheet(context, notifier),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: 'Más opciones',
            onSelected: (value) {
              if (value == 'delete_all') {
                _confirmDeleteAllHistory(context, notifier);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep_rounded, color: Colors.red, size: 20),
                    SizedBox(width: 10),
                    Text('Borrar todo mi historial H.A.B.L.A.',
                        style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. AVISO DE EMERGENCIA SI DETECTA CRISIS
          if (notifier.hasEmergencyAlert)
            EmotionalSafetyBanner(
              onDismiss: notifier.dismissEmergencyAlert,
            ),

          // 2. CHECK-IN EMOCIONAL
          CheckInSelector(
            selectedMood: notifier.selectedMood,
            onMoodSelected: (mood) => notifier.setMood(mood),
          ),

          const SizedBox(height: 4),

          // 3. MODOS DE INTERACCIÓN H.A.B.L.A.
          HablaModeChips(
            activeMode: notifier.currentMode,
            onModeSelected: (mode) => notifier.setMode(mode),
          ),

          const SizedBox(height: 8),

          // 4. LISTA DE MENSAJES
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return _buildMessageBubble(context, msg, notifier);
              },
            ),
          ),

          // 5. INDICADOR DE PROCESANDO
          if (notifier.isProcessing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ana te está escuchando con atención...',
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

          // 5b. PANEL "¿LO HE ENTENDIDO BIEN?" (§4 spec)
          if (notifier.awaitingConfirmation)
            _ConfirmationPanel(notifier: notifier),

          // 5c. BANNER PUENTE HABLA→ANA (§6, §17 spec)
          if (notifier.hasPendingProductivity && !notifier.awaitingConfirmation)
            _ProductivityBridgeBanner(notifier: notifier),

          // 6. ACCIONES TRAS CONVERSAR (Diario Emocional, Organizar en Ana y Empezar Focus)
          if (messages.where((m) => m.isUser).isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _showJournalDraftDialog(context, notifier),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_note, size: 16, color: Colors.purple.shade700),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Guardar Diario',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.purple.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final pending = notifier.activeSession?.summary?.pendingItems ?? [];
                        final userMsgs = messages.where((m) => m.isUser).map((m) => m.text).toList();
                        final sourceText = pending.isNotEmpty
                            ? pending.join('. ')
                            : (userMsgs.isNotEmpty ? userMsgs.last : '');
                        QuickCaptureSheet.show(context, initialText: sourceText);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.indigo.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.playlist_add_check_rounded, size: 16, color: Colors.indigo.shade700),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Organizar',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.indigo.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final pending = notifier.activeSession?.summary?.pendingItems ?? [];
                        final taskHint = pending.isNotEmpty ? pending.first : 'Avanzar con calma';
                        Navigator.pushNamed(
                          context,
                          '/focus',
                          arguments: taskHint,
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.deepOrange.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.timer_outlined, size: 16, color: Colors.deepOrange.shade700),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Focus (25m)',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.deepOrange.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 7. BARRA DE ENTRADA
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSend(notifier),
                      decoration: InputDecoration(
                        hintText: _isVoiceListening
                            ? 'Escuchando tu voz...'
                            : 'Cuéntame lo que sientes o necesitas...',
                        hintStyle: TextStyle(
                          color: _isVoiceListening ? Colors.teal.shade700 : Colors.grey.shade500,
                          fontSize: 14,
                          fontWeight: _isVoiceListening ? FontWeight.w600 : FontWeight.normal,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        filled: true,
                        fillColor: _isVoiceListening ? Colors.teal.shade50 : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: _isVoiceListening
                              ? BorderSide(color: Colors.teal.shade400, width: 1.5)
                              : BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_isVoiceListening)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: VoiceWaveBars(
                        soundLevel: _getVoiceService().soundLevelNotifier,
                        color: Colors.teal.shade700,
                        height: 18,
                        width: 26,
                      ),
                    ),
                  CircleAvatar(
                    backgroundColor: _isVoiceListening
                        ? Colors.teal.shade700
                        : Theme.of(context).colorScheme.primaryContainer,
                    radius: 20,
                    child: IconButton(
                      icon: Icon(
                        _isVoiceListening ? Icons.mic : Icons.mic_none,
                        color: _isVoiceListening
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                      tooltip: _isVoiceListening ? 'Detener dictado' : 'Hablar con Ana',
                      onPressed: _toggleVoiceInput,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    radius: 22,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: () => _handleSend(notifier),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, TalkMessage msg, HablaNotifier notifier) {
    final isUser = msg.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.teal.shade100,
              child: Text(
                'A',
                style: TextStyle(
                  color: Colors.teal.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser
                    ? Theme.of(context).colorScheme.primary
                    : msg.isEmergencyAlert
                        ? Colors.red.shade50
                        : Colors.grey.shade100,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(16),
                ),
                border: msg.isEmergencyAlert
                    ? Border.all(color: Colors.red.shade300)
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: isUser
                          ? Colors.white
                          : msg.isEmergencyAlert
                              ? Colors.red.shade900
                              : Colors.grey.shade900,
                    ),
                  ),
                  if (!isUser && !msg.isEmergencyAlert) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () => notifier.speak(msg.text),
                          child: Row(
                            children: [
                              Icon(Icons.volume_up, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                'Escuchar',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 16,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// §4 spec: Panel "¿Lo he entendido bien?" con botones Sí / Corregir
// ─────────────────────────────────────────────────────────────────────────────

class _ConfirmationPanel extends StatelessWidget {
  final HablaNotifier notifier;

  const _ConfirmationPanel({required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF6B4FA0).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF6B4FA0).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¿Lo he entendido bien?',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B4FA0),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                  label: const Text('Sí, es eso'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF388E3C),
                    side: const BorderSide(color: Color(0xFF388E3C)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  onPressed: notifier.confirmUnderstanding,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Quiero corregir'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFA000),
                    side: const BorderSide(color: Color(0xFFFFA000)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  onPressed: notifier.requestCorrection,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// §6, §17 spec: Banner puente HABLA → productividad Ana
// ─────────────────────────────────────────────────────────────────────────────

class _ProductivityBridgeBanner extends StatelessWidget {
  final HablaNotifier notifier;

  const _ProductivityBridgeBanner({required this.notifier});

  @override
  Widget build(BuildContext context) {
    final items = notifier.pendingProductivityItems;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.teal.shade700),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'He detectado cosas prácticas que puedo organizar en Ana:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.teal.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...items.take(4).map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 5, color: Colors.teal.shade600),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(fontSize: 12.5, color: Colors.teal.shade900),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.teal.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () {
                    final organised = notifier.acceptProductivityBridge();
                    QuickCaptureSheet.show(
                      context,
                      initialText: organised.join('. '),
                    );
                  },
                  child: const Text('Organizar en Ana'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.teal.shade700,
                  textStyle: const TextStyle(fontSize: 12),
                ),
                onPressed: notifier.dismissProductivityBridge,
                child: const Text('No ahora'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
