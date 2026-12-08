/// Entidad que representa un insight emocional derivado del análisis de
/// sesiones H.A.B.L.A. a lo largo del tiempo.
///
/// IMPORTANTE: Los insights son DESCRIPTIVOS, no diagnósticos.
/// Describen patrones observados en las propias palabras del usuario,
/// nunca infieren trastornos ni condiciones clínicas.
class EmotionalInsight {
  final String id;
  final String userId;
  final DateTime generatedAt;
  final String pattern;       // Patrón observado en lenguaje natural
  final String observation;   // Descripción concreta del patrón
  final List<String> relatedEmotions; // Emociones mencionadas frecuentemente
  final List<String> relatedTopics;   // Temas recurrentes
  final int sessionCount;     // Número de sesiones analizadas
  final DateRange period;     // Período analizado

  const EmotionalInsight({
    required this.id,
    required this.userId,
    required this.generatedAt,
    required this.pattern,
    required this.observation,
    this.relatedEmotions = const [],
    this.relatedTopics = const [],
    required this.sessionCount,
    required this.period,
  });
}

class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});

  int get days => end.difference(start).inDays;
}

/// Datos de tendencia de humor para la vista de gráficos.
class MoodTrend {
  final DateTime date;
  final String mood;  // emoji del mood
  final double score; // 0.0 (muy mal) – 1.0 (muy bien)
  final String? mode; // modo de la sesión

  const MoodTrend({
    required this.date,
    required this.mood,
    required this.score,
    this.mode,
  });
}

/// Frecuencia de una emoción observada en un período.
class EmotionFrequency {
  final String emotion;
  final int count;
  final double percentage;

  const EmotionFrequency({
    required this.emotion,
    required this.count,
    required this.percentage,
  });
}
