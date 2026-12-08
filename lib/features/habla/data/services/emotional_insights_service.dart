import '../../domain/entities/emotional_insight.dart';
import '../../domain/entities/talk_session.dart';

/// Servicio que analiza las sesiones H.A.B.L.A. históricas para extraer
/// insights emocionales y tendencias de humor.
///
/// PRINCIPIOS:
/// - Solo describe patrones, nunca diagnóstica.
/// - Solo opera con el consentimiento explícito del usuario.
/// - Utiliza únicamente el historial local del usuario.
class EmotionalInsightsService {
  EmotionalInsightsService._();

  // Mapeo emoji → score numérico para cálculos de tendencia.
  static const _moodScores = {
    '😄': 1.0,
    '🙂': 0.75,
    '😐': 0.5,
    '😕': 0.35,
    '😞': 0.15,
    '😣': 0.0,
  };

  static const _moodLabels = {
    '😄': 'Muy bien',
    '🙂': 'Bastante bien',
    '😐': 'Normal',
    '😕': 'Regular',
    '😞': 'Mal',
    '😣': 'Muy mal',
  };

  // ---------------------------------------------------------------------------
  // API pública
  // ---------------------------------------------------------------------------

  /// Genera la lista de trends de humor para las últimas [days] días.
  static List<MoodTrend> buildMoodTrends(
    List<TalkSession> sessions, {
    int days = 30,
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filtered =
        sessions
            .where((s) => s.startedAt.isAfter(cutoff) && s.moodCheckIn != null)
            .toList()
          ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

    return filtered.map((s) {
      final mood = s.moodCheckIn!;
      return MoodTrend(
        date: s.startedAt,
        mood: mood,
        score: _moodScores[mood] ?? 0.5,
        mode: s.mode,
      );
    }).toList();
  }

  /// Calcula la frecuencia de emociones detectadas en las sesiones.
  static List<EmotionFrequency> buildEmotionFrequencies(
    List<TalkSession> sessions, {
    int days = 30,
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filtered = sessions.where((s) => s.startedAt.isAfter(cutoff));

    final Map<String, int> counts = {};
    int total = 0;

    for (final session in filtered) {
      for (final obs in session.observations) {
        final emotion = obs.descriptor.toLowerCase();
        counts[emotion] = (counts[emotion] ?? 0) + 1;
        total++;
      }
    }

    if (total == 0) return [];

    final sorted =
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return sorted.map((e) {
      return EmotionFrequency(
        emotion: e.key,
        count: e.value,
        percentage: e.value / total,
      );
    }).toList();
  }

  /// Genera insights textuales descriptivos a partir de las sesiones.
  /// Solo genera insights si hay ≥ 3 sesiones en el período.
  static List<EmotionalInsight> generateInsights(
    List<TalkSession> sessions,
    String userId, {
    int days = 30,
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filtered =
        sessions.where((s) => s.startedAt.isAfter(cutoff)).toList();

    if (filtered.length < 3) return [];

    final insights = <EmotionalInsight>[];
    final period = DateRange(start: cutoff, end: DateTime.now());

    // Insight 1: Mood promedio
    final moods =
        filtered
            .where((s) => s.moodCheckIn != null)
            .map((s) => _moodScores[s.moodCheckIn!] ?? 0.5)
            .toList();

    if (moods.isNotEmpty) {
      final avg = moods.reduce((a, b) => a + b) / moods.length;
      final moodLabel = _moodLabelFromScore(avg);
      insights.add(
        EmotionalInsight(
          id: 'insight_mood_${DateTime.now().millisecondsSinceEpoch}',
          userId: userId,
          generatedAt: DateTime.now(),
          pattern: 'Estado de ánimo general',
          observation:
              'En los últimos $days días tu estado de ánimo antes de las '
              'sesiones ha sido principalmente "$moodLabel". Esto es solo '
              'lo que has indicado al inicio de cada conversación.',
          relatedEmotions: [],
          relatedTopics: [],
          sessionCount: filtered.length,
          period: period,
        ),
      );
    }

    // Insight 2: Emoción más frecuente
    final emotionFreqs = buildEmotionFrequencies(sessions, days: days);
    if (emotionFreqs.isNotEmpty) {
      final topEmotion = emotionFreqs.first;
      if (topEmotion.count >= 2) {
        insights.add(
          EmotionalInsight(
            id: 'insight_emotion_${DateTime.now().millisecondsSinceEpoch + 1}',
            userId: userId,
            generatedAt: DateTime.now(),
            pattern: 'Emoción más mencionada',
            observation:
                'Has mencionado "${topEmotion.emotion}" con frecuencia en tus '
                'conversaciones de los últimos $days días '
                '(${topEmotion.count} veces). Esto es algo que has expresado '
                'en tus propias palabras.',
            relatedEmotions:
                emotionFreqs.take(3).map((e) => e.emotion).toList(),
            relatedTopics: [],
            sessionCount: filtered.length,
            period: period,
          ),
        );
      }
    }

    // Insight 3: Modo más usado
    final modeCounts = <String, int>{};
    for (final s in filtered) {
      modeCounts[s.mode] = (modeCounts[s.mode] ?? 0) + 1;
    }
    if (modeCounts.isNotEmpty) {
      final topMode = modeCounts.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );
      final modeLabel = _modeLabel(topMode.key);
      insights.add(
        EmotionalInsight(
          id: 'insight_mode_${DateTime.now().millisecondsSinceEpoch + 2}',
          userId: userId,
          generatedAt: DateTime.now(),
          pattern: 'Uso de H.A.B.L.A.',
          observation:
              'En los últimos $days días has usado principalmente el modo '
              '"$modeLabel" (${topMode.value} sesiones de ${filtered.length} en '
              'total). Eso puede reflejar qué tipo de apoyo te ha resultado '
              'más útil últimamente.',
          relatedEmotions: [],
          relatedTopics: [topMode.key],
          sessionCount: filtered.length,
          period: period,
        ),
      );
    }

    // Insight 4: Frecuencia de uso
    if (filtered.length >= 5) {
      final freq = filtered.length / (days / 7); // sesiones por semana
      insights.add(
        EmotionalInsight(
          id: 'insight_freq_${DateTime.now().millisecondsSinceEpoch + 3}',
          userId: userId,
          generatedAt: DateTime.now(),
          pattern: 'Frecuencia de uso',
          observation:
              'Has tenido una media de ${freq.toStringAsFixed(1)} '
              'sesiones por semana en los últimos $days días. Usar H.A.B.L.A. '
              'con regularidad puede ayudarte a poner pensamientos en orden '
              'más fácilmente con el tiempo.',
          relatedEmotions: [],
          relatedTopics: [],
          sessionCount: filtered.length,
          period: period,
        ),
      );
    }

    return insights;
  }

  /// Calcula estadísticas resumidas del período.
  static InsightsSummary buildSummary(
    List<TalkSession> sessions, {
    int days = 30,
  }) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filtered =
        sessions.where((s) => s.startedAt.isAfter(cutoff)).toList();

    final moods =
        filtered
            .where((s) => s.moodCheckIn != null)
            .map((s) => _moodScores[s.moodCheckIn!] ?? 0.5)
            .toList();

    final avgMoodScore =
        moods.isNotEmpty ? moods.reduce((a, b) => a + b) / moods.length : null;

    final emotionFreqs = buildEmotionFrequencies(sessions, days: days);

    return InsightsSummary(
      sessionCount: filtered.length,
      periodDays: days,
      avgMoodScore: avgMoodScore,
      avgMoodLabel:
          avgMoodScore != null ? _moodLabelFromScore(avgMoodScore) : null,
      topEmotions: emotionFreqs.take(3).map((e) => e.emotion).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers privados
  // ---------------------------------------------------------------------------

  static String _moodLabelFromScore(double score) {
    if (score >= 0.85) return _moodLabels['😄']!;
    if (score >= 0.65) return _moodLabels['🙂']!;
    if (score >= 0.45) return _moodLabels['😐']!;
    if (score >= 0.25) return _moodLabels['😕']!;
    if (score >= 0.1) return _moodLabels['😞']!;
    return _moodLabels['😣']!;
  }

  static String _modeLabel(String mode) {
    switch (mode) {
      case 'desahogo':
        return 'Desahogarme';
      case 'ordenar':
        return 'Ordenar mis pensamientos';
      case 'reflexionar':
        return 'Reflexionar';
      case 'accion':
        return 'Pasar a la acción';
      default:
        return mode;
    }
  }
}

/// Resumen estadístico para la cabecera de la vista de insights.
class InsightsSummary {
  final int sessionCount;
  final int periodDays;
  final double? avgMoodScore;
  final String? avgMoodLabel;
  final List<String> topEmotions;

  const InsightsSummary({
    required this.sessionCount,
    required this.periodDays,
    this.avgMoodScore,
    this.avgMoodLabel,
    this.topEmotions = const [],
  });
}
