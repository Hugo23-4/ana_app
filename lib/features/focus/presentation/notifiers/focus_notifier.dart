import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../domain/entities/focus_session.dart';
import '../../domain/entities/focus_stats.dart';
import '../../domain/usecases/get_focus_sessions_usecase.dart';
import '../../domain/usecases/save_focus_session_usecase.dart';
import '../../domain/usecases/get_focus_stats_usecase.dart';

enum FocusTimerStatus { idle, running, paused, completed }

enum FocusModeType { focus, shortBreak, longBreak }

class FocusNotifier extends ChangeNotifier {
  final GetFocusSessionsUseCase getFocusSessionsUseCase;
  final SaveFocusSessionUseCase saveFocusSessionUseCase;
  final GetFocusStatsUseCase getFocusStatsUseCase;
  final FlutterTts? _tts;

  Timer? _timer;
  StreamSubscription<List<FocusSession>>? _sessionsSub;
  StreamSubscription<FocusStats>? _statsSub;

  FocusTimerStatus _status = FocusTimerStatus.idle;
  FocusModeType _mode = FocusModeType.focus;

  int _totalDurationSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;

  String _currentTaskTitle = 'Enfoque general';
  String? _currentTaskId;

  FocusStats _stats = const FocusStats();
  List<FocusSession> _recentSessions = [];
  bool _ttsEnabled = true;

  FocusNotifier({
    required this.getFocusSessionsUseCase,
    required this.saveFocusSessionUseCase,
    required this.getFocusStatsUseCase,
    FlutterTts? tts,
    bool enableTts = true,
  }) : _tts = tts ?? (enableTts ? FlutterTts() : null) {
    if (_tts != null) {
      _initTts();
    }
    _subscribeStreams();
  }

  FocusTimerStatus get status => _status;
  FocusModeType get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  int get totalDurationSeconds => _totalDurationSeconds;
  String get currentTaskTitle => _currentTaskTitle;
  String? get currentTaskId => _currentTaskId;
  FocusStats get stats => _stats;
  List<FocusSession> get recentSessions => List.unmodifiable(_recentSessions);
  bool get ttsEnabled => _ttsEnabled;

  double get progressRatio {
    if (_totalDurationSeconds == 0) return 0.0;
    return (1.0 - (_remainingSeconds / _totalDurationSeconds)).clamp(0.0, 1.0);
  }

  String get formattedTime {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _initTts() async {
    try {
      await _tts?.setLanguage("es-ES");
      await _tts?.setSpeechRate(0.9);
      await _tts?.setVolume(1.0);
    } catch (e) {
      debugPrint('Error en TTS Focus: $e');
    }
  }

  void _subscribeStreams() {
    _sessionsSub?.cancel();
    _sessionsSub = getFocusSessionsUseCase().listen((list) {
      _recentSessions = list;
      notifyListeners();
    });

    _statsSub?.cancel();
    _statsSub = getFocusStatsUseCase().listen((s) {
      _stats = s;
      notifyListeners();
    });
  }

  void toggleTts() {
    _ttsEnabled = !_ttsEnabled;
    notifyListeners();
  }

  void startSession({
    String? taskTitle,
    String? taskId,
    int minutes = 25,
    FocusModeType mode = FocusModeType.focus,
  }) {
    _timer?.cancel();
    _mode = mode;
    _totalDurationSeconds = minutes * 60;
    _remainingSeconds = _totalDurationSeconds;
    if (taskTitle != null && taskTitle.trim().isNotEmpty) {
      _currentTaskTitle = taskTitle.trim();
    }
    _currentTaskId = taskId;
    _status = FocusTimerStatus.running;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _remainingSeconds = 0;
        timer.cancel();
        _onSessionCompleted();
      }
    });
  }

  void pause() {
    if (_status == FocusTimerStatus.running) {
      _timer?.cancel();
      _status = FocusTimerStatus.paused;
      notifyListeners();
    }
  }

  void resume() {
    if (_status == FocusTimerStatus.paused) {
      _status = FocusTimerStatus.running;
      notifyListeners();

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
          notifyListeners();
        } else {
          _remainingSeconds = 0;
          timer.cancel();
          _onSessionCompleted();
        }
      });
    }
  }

  void stop() {
    _timer?.cancel();
    _status = FocusTimerStatus.idle;
    _remainingSeconds = _totalDurationSeconds;
    notifyListeners();
  }

  void reset({int minutes = 25, FocusModeType mode = FocusModeType.focus}) {
    _timer?.cancel();
    _mode = mode;
    _totalDurationSeconds = minutes * 60;
    _remainingSeconds = _totalDurationSeconds;
    _status = FocusTimerStatus.idle;
    notifyListeners();
  }

  Future<void> _onSessionCompleted() async {
    _status = FocusTimerStatus.completed;
    notifyListeners();

    final minutesDone = _totalDurationSeconds ~/ 60;
    final isFocus = _mode == FocusModeType.focus;
    final points = isFocus ? minutesDone : 0;

    if (isFocus) {
      final session = FocusSession(
        id: '',
        userId: '',
        taskTitle: _currentTaskTitle,
        taskId: _currentTaskId,
        durationMinutes: minutesDone,
        completedAt: DateTime.now(),
        pointsEarned: points,
        type: 'focus',
      );

      await saveFocusSessionUseCase(session);

      if (_ttsEnabled) {
        _speak('¡Sesión de enfoque finalizada! Has completado $minutesDone minutos y ganado $points puntos. Tómate un breve descanso.');
      }
    } else {
      if (_ttsEnabled) {
        _speak('Tiempo de descanso terminado. ¿Listo para volver a avanzar?');
      }
    }
  }

  Future<void> _speak(String text) async {
    try {
      await _tts?.stop();
      await _tts?.speak(text);
    } catch (e) {
      debugPrint('Error en TTS speak Focus: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sessionsSub?.cancel();
    _statsSub?.cancel();
    _tts?.stop();
    super.dispose();
  }
}
