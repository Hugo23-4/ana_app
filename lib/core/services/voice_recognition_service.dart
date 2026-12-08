import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'speech_text_sanitizer.dart';

/// Modalidad de escucha del motor de reconocimiento.
enum VoiceRecognitionMode {
  /// Optimizado para órdenes cortas ("comprar leche", "organiza mi semana").
  /// Espera pausas breves (2.5s) y limpia saludos/invocaciones.
  command,

  /// Optimizado para dictados largos (H.A.B.L.A., notas, reflexiones).
  /// Espera pausas más tolerantes (5s) e interpreta puntuación dictada ("coma", "punto").
  dictation,
}

/// Estado reactivo del servicio de voz.
enum VoiceRecognitionState {
  idle,
  initializing,
  listening,
  processing,
  error,
}

/// Servicio centralizado y optimizado de reconocimiento de voz (Speech-to-Text).
/// Proporciona inicialización segura, fallback ante errores de permisos,
/// soporte para español, notificaciones de volumen (sound level) reactivas
/// para animación de ondas sonoras, retroalimentación háptica y normalización textual.
class VoiceRecognitionService {
  final stt.SpeechToText _speech;
  bool _isInitialized = false;
  bool _isAvailable = false;
  String _selectedLocaleId = 'es_ES';

  final ValueNotifier<VoiceRecognitionState> stateNotifier =
      ValueNotifier<VoiceRecognitionState>(VoiceRecognitionState.idle);

  /// Nivel de volumen normalizado entre 0.0 (silencio) y 1.0 (volumen alto).
  final ValueNotifier<double> soundLevelNotifier = ValueNotifier<double>(0.0);

  /// Transcripción en tiempo real de las palabras reconocidas.
  final ValueNotifier<String> transcriptNotifier = ValueNotifier<String>('');

  VoiceRecognitionService({stt.SpeechToText? speech})
      : _speech = speech ?? stt.SpeechToText();

  bool get isInitialized => _isInitialized;
  bool get isAvailable => _isAvailable;
  bool get isListening => _speech.isListening;
  String get selectedLocaleId => _selectedLocaleId;
  VoiceRecognitionState get state => stateNotifier.value;
  double get soundLevel => soundLevelNotifier.value;
  String get transcript => transcriptNotifier.value;

  /// Inicializa el motor de reconocimiento de voz.
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String errorMsg)? onError,
  }) async {
    if (_isInitialized) return _isAvailable;

    stateNotifier.value = VoiceRecognitionState.initializing;

    try {
      _isAvailable = await _speech.initialize(
        onStatus: (status) {
          debugPrint('[VoiceRecognition] Status: $status');
          if (status == 'notListening' || status == 'done') {
            if (stateNotifier.value == VoiceRecognitionState.listening) {
              stateNotifier.value = VoiceRecognitionState.idle;
            }
            soundLevelNotifier.value = 0.0;
          } else if (status == 'listening') {
            stateNotifier.value = VoiceRecognitionState.listening;
          }
          onStatus?.call(status);
        },
        onError: (SpeechRecognitionError error) {
          debugPrint('[VoiceRecognition] Error: ${error.errorMsg} (permanent: ${error.permanent})');
          stateNotifier.value = VoiceRecognitionState.error;
          soundLevelNotifier.value = 0.0;
          onError?.call(error.errorMsg);
        },
        debugLogging: kDebugMode,
      );

      if (_isAvailable) {
        try {
          final locales = await _speech.locales();
          final esLocale = locales.where((loc) => loc.localeId.toLowerCase().startsWith('es'));
          if (esLocale.isNotEmpty) {
            _selectedLocaleId = esLocale.first.localeId;
          } else if (locales.isNotEmpty) {
            _selectedLocaleId = locales.first.localeId;
          }
        } catch (_) {
          _selectedLocaleId = 'es_ES';
        }
      }

      _isInitialized = true;
      stateNotifier.value = VoiceRecognitionState.idle;
      return _isAvailable;
    } catch (e) {
      debugPrint('[VoiceRecognition] Error initializing: $e');
      _isInitialized = true;
      _isAvailable = false;
      stateNotifier.value = VoiceRecognitionState.error;
      onError?.call('No se pudo inicializar el micrófono: $e');
      return false;
    }
  }

  /// Inicia la escucha activa de voz.
  /// [mode]: comando corto o dictado extendido.
  /// [sanitizeText]: si aplica limpieza automática con [SpeechTextSanitizer].
  Future<bool> startListening({
    required void Function(String words, bool isFinal) onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    VoiceRecognitionMode mode = VoiceRecognitionMode.command,
    bool sanitizeText = true,
    void Function(double normalizedLevel)? onSoundLevel,
  }) async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) return false;
    }

    if (!_isAvailable) {
      stateNotifier.value = VoiceRecognitionState.error;
      return false;
    }

    if (_speech.isListening) {
      await _speech.stop();
    }

    // Vibración táctil de inicio de escucha
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    stateNotifier.value = VoiceRecognitionState.listening;
    transcriptNotifier.value = '';
    soundLevelNotifier.value = 0.0;

    final defaultPause = mode == VoiceRecognitionMode.command
        ? const Duration(milliseconds: 2800)
        : const Duration(seconds: 5);

    final defaultListenMax = mode == VoiceRecognitionMode.command
        ? const Duration(seconds: 30)
        : const Duration(minutes: 2);

    final sttListenMode = mode == VoiceRecognitionMode.command
        ? stt.ListenMode.confirmation
        : stt.ListenMode.dictation;

    try {
      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          final rawWords = result.recognizedWords;
          final processedWords = sanitizeText
              ? (mode == VoiceRecognitionMode.command
                  ? SpeechTextSanitizer.sanitizeCommand(rawWords)
                  : SpeechTextSanitizer.sanitizeDictation(rawWords))
              : rawWords;

          transcriptNotifier.value = processedWords;
          if (result.finalResult) {
            stateNotifier.value = VoiceRecognitionState.processing;
            soundLevelNotifier.value = 0.0;
          }

          onResult(processedWords, result.finalResult);
        },
        onSoundLevelChange: (level) {
          final normalized = _normalizeSoundLevel(level);
          soundLevelNotifier.value = normalized;
          onSoundLevel?.call(normalized);
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId ?? _selectedLocaleId,
          listenFor: listenFor ?? defaultListenMax,
          pauseFor: pauseFor ?? defaultPause,
          cancelOnError: true,
          partialResults: true,
          listenMode: sttListenMode,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('[VoiceRecognition] Error starting listen: $e');
      stateNotifier.value = VoiceRecognitionState.error;
      return false;
    }
  }

  /// Normaliza el volumen recibido por la plataforma (Android o iOS) en 0.0 .. 1.0
  double _normalizeSoundLevel(double level) {
    if (level.isNaN || level.isInfinite) return 0.0;

    // En iOS suele ser dB negativos (-60..0)
    if (level < 0) {
      final norm = (level + 55.0) / 55.0;
      return norm.clamp(0.0, 1.0);
    }

    // En Android suele ser un valor positivo entre 0 y 10 (o -2..10)
    final norm = (level + 2.0) / 12.0;
    return math.min(1.0, math.max(0.0, norm));
  }

  /// Detiene la escucha y confirma lo reconocido.
  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        // Vibración táctil ligera al detener
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        await _speech.stop();
      }
      stateNotifier.value = VoiceRecognitionState.idle;
      soundLevelNotifier.value = 0.0;
    } catch (e) {
      debugPrint('[VoiceRecognition] Error stopping: $e');
    }
  }

  /// Cancela la escucha descartando el audio en curso.
  Future<void> cancelListening() async {
    try {
      if (_speech.isListening) {
        await _speech.cancel();
      }
      stateNotifier.value = VoiceRecognitionState.idle;
      soundLevelNotifier.value = 0.0;
      transcriptNotifier.value = '';
    } catch (e) {
      debugPrint('[VoiceRecognition] Error canceling: $e');
    }
  }
}
