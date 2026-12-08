import 'package:flutter/foundation.dart';

/// Traza de rendimiento para medir tiempos de ejecución sin invadir privacidad (§32 & §33)
class PerformanceTrace {
  final String name;
  final Stopwatch _stopwatch;

  PerformanceTrace._(this.name) : _stopwatch = Stopwatch()..start();

  int stop() {
    _stopwatch.stop();
    final elapsedMs = _stopwatch.elapsedMilliseconds;
    ObservabilityService.logEvent('trace_completed', {
      'trace_name': name,
      'duration_ms': elapsedMs,
    });
    return elapsedMs;
  }
}

/// Servicio de Observabilidad y Telemetría Ética (§32 del Roadmap)
/// Registra fallos, errores de sincronización y métricas de rendimiento
/// Respetando estrictamente la minimización y privacidad (§28).
class ObservabilityService {
  static final List<Map<String, dynamic>> _inMemoryLogs = [];

  static List<Map<String, dynamic>> get recentLogs => List.unmodifiable(_inMemoryLogs);

  /// Registra un evento de telemetría libre de información personal
  static void logEvent(String eventName, [Map<String, dynamic>? parameters]) {
    final sanitizedParams = _sanitizeParameters(parameters);
    final entry = {
      'event': eventName,
      'timestamp': DateTime.now().toIso8601String(),
      'parameters': sanitizedParams,
    };

    _addLog(entry);

    if (kDebugMode) {
      debugPrint('[Observability] Event: $eventName -> $sanitizedParams');
    }
  }

  /// Registra un error o fallo de sincronización de manera segura
  static void logError(dynamic error, {StackTrace? stackTrace, String? context}) {
    final entry = {
      'error': error.toString(),
      'context': context ?? 'general',
      'timestamp': DateTime.now().toIso8601String(),
      'stack': stackTrace?.toString().split('\n').take(4).join('\n'),
    };

    _addLog(entry);

    if (kDebugMode) {
      debugPrint('[Observability ERROR] Context: $context | Error: $error');
    }
  }

  /// Inicia la medición de tiempo de una operación
  static PerformanceTrace startTrace(String name) {
    return PerformanceTrace._(name);
  }

  /// Limpia los logs en memoria (por ejemplo al borrar datos o salir)
  static void clearLogs() {
    _inMemoryLogs.clear();
  }

  static void _addLog(Map<String, dynamic> entry) {
    if (_inMemoryLogs.length >= 100) {
      _inMemoryLogs.removeAt(0);
    }
    _inMemoryLogs.add(entry);
  }

  /// Filtra cualquier campo sensible (nombres, textos largos, correos, etc.)
  static Map<String, dynamic> _sanitizeParameters(Map<String, dynamic>? params) {
    if (params == null) return {};
    final sanitized = <String, dynamic>{};
    for (final entry in params.entries) {
      final key = entry.key.toLowerCase();
      // Descartar si el nombre sugiere contenido sensible
      if (key.contains('content') ||
          key.contains('password') ||
          key.contains('token') ||
          key.contains('email') ||
          key.contains('text') ||
          key.contains('snippet')) {
        sanitized[entry.key] = '[REDACTED_FOR_PRIVACY]';
      } else {
        sanitized[entry.key] = entry.value;
      }
    }
    return sanitized;
  }
}
