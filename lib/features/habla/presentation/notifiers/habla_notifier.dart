import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/talk_session.dart';
import '../../domain/entities/talk_message.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/emotional_observation.dart';
import '../../domain/entities/talk_summary.dart';
import '../../domain/usecases/get_talk_sessions_usecase.dart';
import '../../domain/usecases/save_talk_session_usecase.dart';
import '../../domain/usecases/delete_talk_session_usecase.dart';
import '../../domain/usecases/get_journal_entries_usecase.dart';
import '../../domain/usecases/save_journal_entry_usecase.dart';
import '../../domain/usecases/delete_journal_entry_usecase.dart';
import '../../data/services/habla_nlp_service.dart';

class HablaNotifier extends ChangeNotifier {
  final GetTalkSessionsUseCase getTalkSessionsUseCase;
  final SaveTalkSessionUseCase saveTalkSessionUseCase;
  final DeleteTalkSessionUseCase deleteTalkSessionUseCase;
  final GetJournalEntriesUseCase getJournalEntriesUseCase;
  final SaveJournalEntryUseCase saveJournalEntryUseCase;
  final DeleteJournalEntryUseCase deleteJournalEntryUseCase;
  final HablaNlpService nlpService;
  final FlutterTts? _tts;
  final FirebaseAuth? _auth;
  final String? _customUserId;

  StreamSubscription<List<TalkSession>>? _sessionsSub;
  StreamSubscription<List<JournalEntry>>? _journalSub;

  List<TalkSession> _sessions = [];
  List<JournalEntry> _journalEntries = [];
  TalkSession? _activeSession;
  String _currentMode = 'desahogo';
  String? _selectedMood;
  bool _isProcessing = false;
  bool _hasEmergencyAlert = false;
  bool _ttsEnabled = false;
  bool _ephemeralMode = false;
  int _reflectionStep = 0;           // §5 spec: preguntas progresivas
  bool _awaitingConfirmation = false; // §4 spec: "¿Lo he entendido bien?"
  List<String> _pendingProductivityItems = const []; // §6 spec: puente HABLA→Ana

  HablaNotifier({
    required this.getTalkSessionsUseCase,
    required this.saveTalkSessionUseCase,
    required this.deleteTalkSessionUseCase,
    required this.getJournalEntriesUseCase,
    required this.saveJournalEntryUseCase,
    required this.deleteJournalEntryUseCase,
    HablaNlpService? nlpService,
    FlutterTts? tts,
    FirebaseAuth? auth,
    String? userId,
    bool enableTts = true,
  })  : nlpService = nlpService ?? HablaNlpService(),
        _tts = tts ?? (enableTts ? FlutterTts() : null),
        _auth = auth,
        _customUserId = userId {
    if (_tts != null) {
      _initTts();
    }
    _subscribeStreams();
  }

  String get _currentUserId {
    if (_customUserId != null && _customUserId.isNotEmpty) return _customUserId;
    final uid = _auth?.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) return uid;
    try {
      final fUid = FirebaseAuth.instance.currentUser?.uid;
      return (fUid != null && fUid.isNotEmpty) ? fUid : 'guest_user';
    } catch (_) {
      return 'guest_user';
    }
  }

  String get currentUserId => _currentUserId;
  List<TalkSession> get sessions => List.unmodifiable(_sessions);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);
  TalkSession? get activeSession => _activeSession;
  String get currentMode => _currentMode;
  String? get selectedMood => _selectedMood;
  bool get isProcessing => _isProcessing;
  bool get hasEmergencyAlert => _hasEmergencyAlert;
  bool get ttsEnabled => _ttsEnabled;
  bool get ephemeralMode => _ephemeralMode;
  int get reflectionStep => _reflectionStep;
  bool get awaitingConfirmation => _awaitingConfirmation;
  List<String> get pendingProductivityItems => List.unmodifiable(_pendingProductivityItems);
  bool get hasPendingProductivity => _pendingProductivityItems.isNotEmpty;

  void setEphemeralMode(bool enabled) {
    _ephemeralMode = enabled;
    notifyListeners();
  }


  Future<void> _initTts() async {
    try {
      await _tts?.setLanguage("es-ES");
      await _tts?.setSpeechRate(0.85);
      await _tts?.setVolume(1.0);
    } catch (e) {
      debugPrint('Error configurando TTS en H.A.B.L.A.: $e');
    }
  }

  void _subscribeStreams() {
    _sessionsSub?.cancel();
    _sessionsSub = getTalkSessionsUseCase().listen((list) {
      _sessions = list;
      notifyListeners();
    });

    _journalSub?.cancel();
    _journalSub = getJournalEntriesUseCase().listen((list) {
      _journalEntries = list;
      notifyListeners();
    });
  }

  void toggleTts() {
    _ttsEnabled = !_ttsEnabled;
    if (!_ttsEnabled) {
      _tts?.stop();
    }
    notifyListeners();
  }

  void dismissEmergencyAlert() {
    _hasEmergencyAlert = false;
    notifyListeners();
  }

  void setMode(String mode) {
    _currentMode = mode;
    _reflectionStep = 0; // reiniciar preguntas al cambiar de modo
    _awaitingConfirmation = false;
    _pendingProductivityItems = const [];
    if (_activeSession != null) {
      _activeSession = _activeSession!.copyWith(mode: mode);
    }
    notifyListeners();
  }

  void setMood(String mood) {
    _selectedMood = mood;
    if (_activeSession != null) {
      _activeSession = _activeSession!.copyWith(moodCheckIn: mood);
    }
    notifyListeners();
  }

  void startNewSession({String? mood, String mode = 'desahogo'}) {
    _currentMode = mode;
    _selectedMood = mood;
    _hasEmergencyAlert = false;
    _reflectionStep = 0;
    _awaitingConfirmation = false;
    _pendingProductivityItems = const [];

    final initialGreeting = _getModeGreeting(mode, mood);
    final initialAnaMessage = TalkMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_ana',
      sender: 'ana',
      text: initialGreeting,
      timestamp: DateTime.now(),
    );

    _activeSession = TalkSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId,
      startedAt: DateTime.now(),
      moodCheckIn: mood,
      mode: mode,
      messages: [initialAnaMessage],
      observations: const [],
      summary: const TalkSummary(),
    );

    notifyListeners();

    if (_ttsEnabled) {
      speak(initialGreeting);
    }
  }

  void loadExistingSession(TalkSession session) {
    _activeSession = session;
    _currentMode = session.mode;
    _selectedMood = session.moodCheckIn;
    _hasEmergencyAlert = session.messages.any((m) => m.isEmergencyAlert);
    notifyListeners();
  }

  String _getModeGreeting(String mode, String? mood) {
    final moodEmoji = mood != null ? ' ($mood)' : '';
    switch (mode) {
      case 'desahogo':
        return 'Hola, estoy aquí contigo$moodEmoji. Tómate el tiempo que necesites para contarme qué te pasa por la cabeza. '
            'No hay prisa, ni bien ni mal. ¿Qué necesitas soltar hoy?';
      case 'ordenar':
        return 'Hola$moodEmoji. Vamos a ir paso a paso. Cuéntame qué tienes acumulado o qué te está preocupando y '
            'lo iremos separando en partes claras para que no pese tanto.';
      case 'reflexionar':
        return 'Hola$moodEmoji. Este es un espacio seguro para hacer una pausa y mirarlo con perspectiva. '
            '¿Qué situación o pensamiento te gustaría que examinemos con tranquilidad?';
      case 'accion':
        return 'Hola$moodEmoji. Si sientes que la mente está saturada de tareas o bloqueos, cuéntamelo. '
            'Buscaremos un primer paso diminuto y realista para arrancar sin agobios.';
      default:
        return 'Hola, estoy aquí para escucharte y apoyarte$moodEmoji. ¿De qué te gustaría hablar?';
    }
  }

  Future<void> sendMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _activeSession == null) return;

    final userMessage = TalkMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_user',
      sender: 'user',
      text: clean,
      timestamp: DateTime.now(),
    );

    final updatedMessages = List<TalkMessage>.from(_activeSession!.messages)..add(userMessage);
    _activeSession = _activeSession!.copyWith(messages: updatedMessages);
    _isProcessing = true;
    notifyListeners();

    try {
      final history = updatedMessages.where((m) => m.isUser).map((m) => m.text).toList();

      final result = nlpService.processInput(
        userInput: clean,
        mode: _currentMode,
        conversationHistory: history,
        reflectionStep: _reflectionStep,
      );

      if (result.isEmergencyAlert) {
        _hasEmergencyAlert = true;
      }

      // Avanzar paso de reflexión (§5 spec)
      if (_currentMode == 'reflexionar' && !result.isEmergencyAlert) {
        _reflectionStep = (_reflectionStep + 1)
            .clamp(0, nlpService.totalReflectionSteps - 1);
      }

      // Detectar items prácticos para puente HABLA→Ana (§6, §17 spec)
      if (result.summary != null &&
          result.summary!.pendingItems.isNotEmpty &&
          !result.isEmergencyAlert) {
        _pendingProductivityItems = result.summary!.pendingItems;
        _awaitingConfirmation = _currentMode == 'ordenar' || _currentMode == 'accion';
      }

      final anaMessage = TalkMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}_ana',
        sender: 'ana',
        text: result.text,
        timestamp: DateTime.now(),
        isEmergencyAlert: result.isEmergencyAlert,
      );

      final combinedObs = List<EmotionalObservation>.from(_activeSession!.observations)
        ..addAll(result.observations);

      _activeSession = _activeSession!.copyWith(
        messages: List<TalkMessage>.from(updatedMessages)..add(anaMessage),
        observations: combinedObs,
        summary: result.summary ?? _activeSession!.summary,
      );

      _isProcessing = false;
      notifyListeners();

      if (_ttsEnabled) {
        await speak(result.text);
      }

      // Persistir la sesión en segundo plano solo si no está en modo efímero
      if (!_ephemeralMode) {
        await saveTalkSessionUseCase(_activeSession!);
      }
    } catch (e) {
      _isProcessing = false;
      notifyListeners();
      debugPrint('Error en conversación H.A.B.L.A.: $e');
    }
  }

  Future<void> speak(String text) async {
    try {
      await _tts?.stop();
      await _tts?.speak(text);
    } catch (e) {
      debugPrint('Error en TTS H.A.B.L.A.: $e');
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts?.stop();
    } catch (e) {
      debugPrint('Error deteniendo TTS: $e');
    }
  }

  JournalEntry generateJournalDraft() {
    final session = _activeSession;
    final userMessages = session?.messages.where((m) => m.isUser).map((m) => m.text).toList() ?? [];
    final observations = session?.observations ?? [];
    final mood = _selectedMood ?? '😐';
    final sessionId = session?.id ?? '';

    return nlpService.createJournalDraft(
      userId: _currentUserId,
      sessionId: sessionId,
      userMessages: userMessages,
      observations: observations,
      mood: mood,
    );
  }

  Future<void> saveJournalEntry(JournalEntry entry) async {
    await saveJournalEntryUseCase(entry);
  }

  Future<void> deleteJournalEntry(String entryId) async {
    await deleteJournalEntryUseCase(entryId);
  }

  Future<void> deleteSession(String sessionId) async {
    await deleteTalkSessionUseCase(sessionId);
    if (_activeSession?.id == sessionId) {
      _activeSession = null;
      notifyListeners();
    }
  }

  Future<void> clearAllTalkSessions() async {
    for (final s in _sessions) {
      await deleteTalkSessionUseCase(s.id);
    }
    _activeSession = null;
    notifyListeners();
  }

  Future<void> clearAllJournalEntries() async {
    for (final j in _journalEntries) {
      await deleteJournalEntryUseCase(j.id);
    }
    notifyListeners();
  }

  /// §4 spec: El usuario confirma que Ana lo ha entendido bien.
  void confirmUnderstanding() {
    _awaitingConfirmation = false;
    _pendingProductivityItems = const [];
    notifyListeners();
  }

  /// §4 spec: El usuario quiere corregir el resumen.
  void requestCorrection() {
    _awaitingConfirmation = false;
    _pendingProductivityItems = const [];
    // Enviar mensaje de Ana invitando a corregir
    _addAnaMessage(
      '¡Claro! Cuéntame qué he entendido mal o qué quieres matizar. '
      'Lo volvemos a repasar juntos.',
    );
  }

  /// §6, §17 spec: Puente HABLA→Ana — organiza los items detectados.
  /// Devuelve los items para que la UI los muestre y confirme.
  List<String> acceptProductivityBridge() {
    final items = List<String>.from(_pendingProductivityItems);
    _pendingProductivityItems = const [];
    _awaitingConfirmation = false;
    notifyListeners();
    return items;
  }

  /// §6 spec: El usuario descarta organizar los items.
  void dismissProductivityBridge() {
    _pendingProductivityItems = const [];
    _awaitingConfirmation = false;
    _addAnaMessage(
      'Perfecto, lo dejamos por ahora. Cuando quieras organizarlos, '
      'puedes usar Quick Capture o decirme "organiza mis pendientes".',
    );
  }

  /// Añade un mensaje de Ana directamente (uso interno).
  void _addAnaMessage(String text) {
    if (_activeSession == null) return;
    final msg = TalkMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_ana',
      sender: 'ana',
      text: text,
      timestamp: DateTime.now(),
    );
    _activeSession = _activeSession!.copyWith(
      messages: List<TalkMessage>.from(_activeSession!.messages)..add(msg),
    );
    notifyListeners();
    if (_ttsEnabled) speak(text);
  }

  /// §9, §10 spec: Borra TODAS las sesiones y entradas de diario del usuario.
  Future<void> clearAllHistory() async {
    for (final s in List.from(_sessions)) {
      await deleteTalkSessionUseCase(s.id);
    }
    for (final j in List.from(_journalEntries)) {
      await deleteJournalEntryUseCase(j.id);
    }
    _activeSession = null;
    _reflectionStep = 0;
    _awaitingConfirmation = false;
    _pendingProductivityItems = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionsSub?.cancel();
    _journalSub?.cancel();
    _tts?.stop();
    super.dispose();
  }
}
