import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/habla/domain/entities/professional_resource.dart';
import 'package:ana_app/features/habla/domain/entities/emotional_insight.dart';
import 'package:ana_app/features/habla/domain/entities/talk_session.dart';
import 'package:ana_app/features/habla/domain/entities/talk_message.dart';
import 'package:ana_app/features/habla/domain/entities/emotional_observation.dart';
import 'package:ana_app/features/habla/domain/entities/talk_summary.dart';
import 'package:ana_app/features/habla/data/services/professional_resources_service.dart';
import 'package:ana_app/features/habla/data/services/emotional_insights_service.dart';

void main() {
  // ─────────────────────────────────────────────────────────────────────────
  // DIRECTORIO DE AYUDA PROFESIONAL
  // ─────────────────────────────────────────────────────────────────────────
  group('ProfessionalResourcesService', () {
    test('Devuelve recursos para España (ES)', () {
      final resources = ProfessionalResourcesService.getResourcesForCountry('ES');
      expect(resources, isNotEmpty);
      final ids = resources.map((r) => r.id).toList();
      expect(ids, contains('es_024'));
      expect(ids, contains('es_telefono_esperanza'));
    });

    test('Incluye recursos globales junto a los específicos del país', () {
      final resources = ProfessionalResourcesService.getResourcesForCountry('MX');
      final countries = resources.map((r) => r.countryCode).toSet();
      expect(countries, contains('MX'));
      expect(countries, contains('GLOBAL'));
    });

    test('Código de país normalizado a mayúsculas', () {
      final lower = ProfessionalResourcesService.getResourcesForCountry('es');
      final upper = ProfessionalResourcesService.getResourcesForCountry('ES');
      expect(lower.length, equals(upper.length));
    });

    test('Búsqueda por término funciona correctamente', () {
      final results = ProfessionalResourcesService.search('suicidio');
      expect(results, isNotEmpty);
      for (final r in results) {
        final matched = r.name.toLowerCase().contains('suicidio') ||
            r.description.toLowerCase().contains('suicidio') ||
            r.tags.any((t) => t.toLowerCase().contains('suicidio'));
        expect(matched, isTrue, reason: 'Resource "${r.id}" should match "suicidio"');
      }
    });

    test('El primer resultado de búsqueda tiene ID no vacío', () {
      final results = ProfessionalResourcesService.search('crisis');
      if (results.isNotEmpty) {
        final first = results.first;
        expect(first.id.isNotEmpty, isTrue);
      }
    });

    test('Búsqueda vacía devuelve todos los recursos', () {
      final all = ProfessionalResourcesService.getAll();
      final searched = ProfessionalResourcesService.search('');
      expect(searched.length, equals(all.length));
    });

    test('Filtro por categoría crisisLine devuelve solo líneas de crisis', () {
      final crisis = ProfessionalResourcesService.byCategory(
        ResourceCategory.crisisLine,
      );
      expect(crisis, isNotEmpty);
      for (final r in crisis) {
        expect(r.category, equals(ResourceCategory.crisisLine));
      }
    });

    test('Recursos de crisis tienen teléfono o website', () {
      final crisis = ProfessionalResourcesService.byCategory(
        ResourceCategory.crisisLine,
      );
      for (final r in crisis) {
        final hasContact = r.phone != null || r.website != null;
        expect(hasContact, isTrue,
            reason: 'Crisis resource ${r.id} must have phone or website');
      }
    });

    test('Todos los recursos tienen ID, nombre y descripción no vacíos', () {
      final all = ProfessionalResourcesService.getAll();
      for (final r in all) {
        expect(r.id.isNotEmpty, isTrue, reason: 'ID empty in ${r.id}');
        expect(r.name.isNotEmpty, isTrue, reason: 'Name empty in ${r.id}');
        expect(r.description.isNotEmpty, isTrue,
            reason: 'Description empty in ${r.id}');
      }
    });

    test('CategoryLabel y CategoryEmoji no están vacíos', () {
      for (final cat in ResourceCategory.values) {
        expect(cat.label.isNotEmpty, isTrue);
        expect(cat.emoji.isNotEmpty, isTrue);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // INSIGHTS EMOCIONALES
  // ─────────────────────────────────────────────────────────────────────────
  group('EmotionalInsightsService', () {
    List<TalkSession> buildSessions({
      int count = 5,
      List<String>? moods,
      List<String>? modes,
      int daysBack = 20,
    }) {
      return List.generate(count, (i) {
        final moodList = moods ?? ['😄', '🙂', '😐', '😕', '😞'];
        final modeList = modes ?? ['desahogo', 'ordenar', 'reflexionar', 'accion', 'desahogo'];
        return TalkSession(
          id: 'session_$i',
          userId: 'user_test',
          startedAt: DateTime.now().subtract(Duration(days: daysBack - i * 2)),
          moodCheckIn: moodList[i % moodList.length],
          mode: modeList[i % modeList.length],
          messages: [
            TalkMessage(
              id: 'msg_$i',
              sender: 'user',
              text: 'Me siento preocupado por el trabajo',
              timestamp: DateTime.now().subtract(Duration(days: daysBack - i * 2)),
            ),
          ],
          observations: [
            EmotionalObservation(
              descriptor: 'preocupación',
              snippet: 'El usuario expresó preocupación',
            ),
          ],
          summary: const TalkSummary(),
        );
      });
    }

    test('buildMoodTrends devuelve tendencias para sesiones con mood', () {
      final sessions = buildSessions(count: 5, moods: ['😄', '🙂', '😐', '😕', '😞']);
      final trends = EmotionalInsightsService.buildMoodTrends(sessions, days: 30);
      expect(trends.length, equals(5));
      for (final t in trends) {
        expect(t.score, inInclusiveRange(0.0, 1.0));
        expect(t.mood.isNotEmpty, isTrue);
      }
    });

    test('buildMoodTrends excluye sesiones fuera del período', () {
      final oldSession = TalkSession(
        id: 'old',
        userId: 'user_test',
        startedAt: DateTime.now().subtract(const Duration(days: 60)),
        moodCheckIn: '😄',
        mode: 'desahogo',
        messages: const [],
        observations: const [],
        summary: const TalkSummary(),
      );
      final recentSession = TalkSession(
        id: 'recent',
        userId: 'user_test',
        startedAt: DateTime.now().subtract(const Duration(days: 5)),
        moodCheckIn: '😕',
        mode: 'desahogo',
        messages: const [],
        observations: const [],
        summary: const TalkSummary(),
      );
      final trends = EmotionalInsightsService.buildMoodTrends(
        [oldSession, recentSession],
        days: 30,
      );
      expect(trends.length, equals(1));
      expect(trends.first.mood, equals('😕'));
    });

    test('buildEmotionFrequencies suma correctamente las frecuencias', () {
      final sessions = buildSessions(count: 4);
      final freqs = EmotionalInsightsService.buildEmotionFrequencies(sessions, days: 30);
      expect(freqs, isNotEmpty);
      final totalPercentage = freqs.fold(0.0, (sum, f) => sum + f.percentage);
      expect(totalPercentage, closeTo(1.0, 0.001));
    });

    test('generateInsights devuelve vacío si hay menos de 3 sesiones', () {
      final sessions = buildSessions(count: 2);
      final insights = EmotionalInsightsService.generateInsights(
        sessions,
        'user_test',
        days: 30,
      );
      expect(insights, isEmpty);
    });

    test('generateInsights genera al menos un insight con ≥ 3 sesiones', () {
      final sessions = buildSessions(count: 5);
      final insights = EmotionalInsightsService.generateInsights(
        sessions,
        'user_test',
        days: 30,
      );
      expect(insights, isNotEmpty);
    });

    test('Los insights no contienen lenguaje de diagnóstico clínico', () {
      final sessions = buildSessions(count: 6);
      final insights = EmotionalInsightsService.generateInsights(
        sessions,
        'user_test',
        days: 30,
      );
      final forbiddenTerms = [
        'diagnóstico',
        'trastorno',
        'enfermedad',
        'terapia',
        'medicación',
        'patología',
      ];
      for (final insight in insights) {
        for (final term in forbiddenTerms) {
          expect(
            insight.observation.toLowerCase(),
            isNot(contains(term)),
            reason: 'Insight contains diagnostic term "$term": ${insight.observation}',
          );
        }
      }
    });

    test('buildSummary devuelve 0 sesiones para lista vacía', () {
      final summary = EmotionalInsightsService.buildSummary([], days: 30);
      expect(summary.sessionCount, equals(0));
      expect(summary.avgMoodScore, isNull);
      expect(summary.avgMoodLabel, isNull);
    });

    test('buildSummary calcula avgMoodScore dentro de [0, 1]', () {
      final sessions = buildSessions(count: 5);
      final summary = EmotionalInsightsService.buildSummary(sessions, days: 30);
      if (summary.avgMoodScore != null) {
        expect(summary.avgMoodScore, inInclusiveRange(0.0, 1.0));
      }
    });

    test('DateRange.days calcula días correctamente', () {
      final start = DateTime(2026, 1, 1);
      final end = DateTime(2026, 1, 31);
      final range = DateRange(start: start, end: end);
      expect(range.days, equals(30));
    });

    test('MoodTrend score cero para emoji desconocido no falla', () {
      final session = TalkSession(
        id: 's1',
        userId: 'u',
        startedAt: DateTime.now(),
        moodCheckIn: '🤔', // Emoji no en el mapa
        mode: 'desahogo',
        messages: const [],
        observations: const [],
        summary: const TalkSummary(),
      );
      final trends = EmotionalInsightsService.buildMoodTrends([session], days: 30);
      expect(trends.length, equals(1));
      expect(trends.first.score, equals(0.5)); // fallback default
    });
  });
}
