import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/habla/data/services/habla_nlp_service.dart';
import 'package:ana_app/features/habla/domain/entities/emotional_observation.dart';

void main() {
  group('HablaNlpService — NLP enriquecido y modos', () {
    late HablaNlpService service;

    setUp(() => service = HablaNlpService());

    // ── SEGURIDAD EMOCIONAL ─────────────────────────────────────────────────

    test('Detecta señales de suicidio y activa alerta de emergencia', () {
      final result = service.processInput(
        userInput: 'No quiero vivir más, quiero quitarme la vida',
        mode: 'desahogo',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isTrue);
      expect(result.text, contains('024'));
      expect(result.observations.first.descriptor,
          contains('malestar crítico'));
    });

    test('Detecta señales de violencia/peligro y activa alerta', () {
      final result = service.processInput(
        userInput: 'Me van a agredir, estoy en peligro',
        mode: 'desahogo',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isTrue);
    });

    test('No activa alerta para input emocional normal', () {
      final result = service.processInput(
        userInput: 'Estoy muy agobiado con el trabajo esta semana',
        mode: 'desahogo',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isFalse);
      expect(result.text.isNotEmpty, isTrue);
    });

    // ── DETECCIÓN EMOCIONAL AMPLIADA (§7 spec — 8 categorías) ──────────────

    test('Detecta agobio/saturación', () {
      final result = service.processInput(
        userInput: 'Me siento completamente saturado con todo',
        mode: 'desahogo',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isFalse);
      _hasObservation(result.observations, 'saturación');
    });

    test('Detecta preocupación', () {
      final result = service.processInput(
        userInput: 'Estoy muy preocupado por el resultado',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'preocupación');
    });

    test('Detecta cansancio', () {
      final result = service.processInput(
        userInput: 'Estoy agotada y sin energía para nada',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'cansancio');
    });

    test('Detecta frustración/enfado', () {
      final result = service.processInput(
        userInput: 'Estoy harto de que nadie me escuche, rabia total',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'frustración');
    });

    test('Detecta tristeza', () {
      final result = service.processInput(
        userInput: 'Estoy muy triste y desanimada',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'tristeza');
    });

    test('Detecta confusión/bloqueo', () {
      final result = service.processInput(
        userInput: 'No sé por dónde empezar, me bloqueo totalmente',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'confusión');
    });

    test('Detecta incertidumbre', () {
      final result = service.processInput(
        userInput: 'Tengo mucho miedo al futuro, no sé qué va a pasar',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'incertidumbre');
    });

    test('Detecta motivación/ilusión', () {
      final result = service.processInput(
        userInput: 'Me siento muy ilusionada con el nuevo proyecto',
        mode: 'desahogo',
        conversationHistory: [],
      );
      _hasObservation(result.observations, 'ilusión');
    });

    // ── MODOS ──────────────────────────────────────────────────────────────

    test('Modo desahogo — primer turno invita a seguir contando', () {
      final result = service.processInput(
        userInput: 'Estoy mal',
        mode: 'desahogo',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isFalse);
      expect(result.text.toLowerCase(), anyOf(
        contains('escucho'),
        contains('cuéntame'),
        contains('tiempo'),
      ));
    });

    test('Modo ordenar — genera estructura "He escuchado esto"', () {
      final result = service.processInput(
        userInput: 'Tengo que entregar el proyecto y además comprar material',
        mode: 'ordenar',
        conversationHistory: [],
      );
      expect(result.text, contains('He escuchado esto'));
      expect(result.text, contains('¿Lo he entendido bien?'));
    });

    test('Modo reflexionar — devuelve pregunta de reflexión', () {
      final result = service.processInput(
        userInput: 'Me siento paralizado',
        mode: 'reflexionar',
        conversationHistory: [],
        reflectionStep: 0,
      );
      expect(result.text.isNotEmpty, isTrue);
      // Debe incluir una pregunta (contiene "?")
      expect(result.text, contains('?'));
    });

    test('Modo accion — detecta pendientes y ofrece organizarlos', () {
      final result = service.processInput(
        userInput: 'Tengo que ir al médico, hacer la compra y terminar el informe',
        mode: 'accion',
        conversationHistory: [],
      );
      expect(result.isEmergencyAlert, isFalse);
      expect(result.text.isNotEmpty, isTrue);
      // Debe ofrecer organizar o dar una acción pequeña
      expect(
        result.text.toLowerCase().contains('organiz') ||
            result.text.toLowerCase().contains('pequeña') ||
            result.text.toLowerCase().contains('paso'),
        isTrue,
      );
    });

    // ── REFLEXIÓN PROGRESIVA (§5 spec) ────────────────────────────────────

    test('getReflectionQuestion devuelve distintas preguntas por step', () {
      final q0 = service.getReflectionQuestion(0);
      final q1 = service.getReflectionQuestion(1);
      final q2 = service.getReflectionQuestion(2);
      expect(q0.isNotEmpty, isTrue);
      expect(q0, isNot(equals(q1)));
      expect(q1, isNot(equals(q2)));
    });

    test('getReflectionQuestion no lanza en límites extremos', () {
      expect(() => service.getReflectionQuestion(-1), returnsNormally);
      expect(() => service.getReflectionQuestion(999), returnsNormally);
    });

    test('totalReflectionSteps es mayor que 1', () {
      expect(service.totalReflectionSteps, greaterThan(1));
    });

    // ── DIARIO ENRIQUECIDO ────────────────────────────────────────────────

    test('createJournalDraft usa múltiples mensajes para contexto', () {
      final draft = service.createJournalDraft(
        userId: 'u1',
        sessionId: 's1',
        userMessages: [
          'Hoy ha sido un día muy difícil',
          'Estoy cansado de todo',
          'Creo que necesito descansar',
        ],
        observations: [
          EmotionalObservation(
            descriptor: 'Cansancio o agotamiento expresado',
            snippet: 'Estoy cansado',
          ),
        ],
        mood: '😕',
      );
      expect(draft.felt, contains('Cansancio'));
      expect(draft.understood.isNotEmpty, isTrue);
      expect(draft.nextSteps.isNotEmpty, isTrue);
      expect(draft.mood, equals('😕'));
    });

    test('createJournalDraft funciona con lista de mensajes vacía', () {
      final draft = service.createJournalDraft(
        userId: 'u1',
        sessionId: 's1',
        userMessages: [],
        observations: [],
        mood: '😐',
      );
      expect(draft.felt.isNotEmpty, isTrue);
      expect(draft.understood.isNotEmpty, isTrue);
    });

    // ── PRINCIPIO: NUNCA DIAGNOSTICA ────────────────────────────────────

    test('Ningún modo genera texto diagnóstico clínico', () {
      const forbidden = ['trastorno', 'diagnóstico', 'patología',
          'medicación', 'terapia obligatoria', 'depresión clínica'];
      const inputs = [
        'Me siento muy mal desde hace semanas',
        'Llevo tiempo sin dormir bien y sin ganas',
        'Siento que no puedo más con nada',
      ];
      const modes = ['desahogo', 'ordenar', 'reflexionar', 'accion'];
      for (final input in inputs) {
        for (final mode in modes) {
          final result = service.processInput(
            userInput: input,
            mode: mode,
            conversationHistory: [],
          );
          for (final term in forbidden) {
            expect(
              result.text.toLowerCase(),
              isNot(contains(term)),
              reason: 'Modo $mode generó término diagnóstico "$term"',
            );
          }
        }
      }
    });
  });
}

void _hasObservation(List<EmotionalObservation> obs, String keyword) {
  final found = obs.any((o) => o.descriptor.toLowerCase().contains(keyword));
  expect(found, isTrue,
      reason: 'No se encontró observación con "$keyword" en: '
          '${obs.map((o) => o.descriptor).toList()}');
}

