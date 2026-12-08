import '../../domain/entities/emotional_observation.dart';
import '../../domain/entities/talk_summary.dart';
import '../../domain/entities/journal_entry.dart';
import 'package:ana_app/features/assistant/data/services/intent_parser_service.dart';

class HablaResponseResult {
  final String text;
  final bool isEmergencyAlert;
  final List<EmotionalObservation> observations;
  final TalkSummary? summary;

  const HablaResponseResult({
    required this.text,
    this.isEmergencyAlert = false,
    this.observations = const [],
    this.summary,
  });
}

// Preguntas progresivas del modo "Reflexionar" (§5 HABLA spec)
const _reflectionQuestions = [
  '¿Qué parte de todo lo que me has contado te está pesando más ahora mismo?',
  '¿Eso que te preocupa depende de ti o de otra persona o situación externa?',
  '¿Qué cambiaría para ti si esa cosa se resolviera?',
  '¿Qué pequeño paso —aunque sea mínimo— podrías dar tú solo?',
  '¿Qué necesitarías para sentir algo más de control sobre esto?',
];

class HablaNlpService {
  final IntentParserService _intentParser;

  HablaNlpService({IntentParserService? intentParser})
      : _intentParser = intentParser ?? IntentParserService();

  // ─── API PÚBLICA ────────────────────────────────────────────────────────────

  /// Evalúa el mensaje del usuario con filtro de seguridad emocional,
  /// empatía adaptada al modo y detección de elementos prácticos.
  HablaResponseResult processInput({
    required String userInput,
    required String mode,
    required List<String> conversationHistory,
    int reflectionStep = 0,
  }) {
    final clean = userInput.trim();
    final lower = clean.toLowerCase();

    // 1. PROTOCOLO DE SEGURIDAD EMOCIONAL (prioridad máxima)
    if (_detectRiskSignals(lower)) {
      return HablaResponseResult(
        text: _getEmergencyResponse(),
        isEmergencyAlert: true,
        observations: [
          EmotionalObservation(
            descriptor: 'Señales de malestar crítico expresadas',
            snippet: clean,
            intensity: 'intensa',
          ),
        ],
      );
    }

    // 2. OBSERVACIONES EMOCIONALES DESCRIPTIVAS (§7 spec — nunca diagnósticos)
    final observations = _detectEmotionalObservations(clean, lower);

    // 3. DETECCIÓN DE ELEMENTOS PRÁCTICOS (tareas, compras, eventos)
    final practicalProposals = _intentParser.parse(clean);

    // 4. RESUMEN ESTRUCTURADO (modo "Ordenar" y "Accion")
    final summary = _buildSummary(clean, lower, observations, practicalProposals);

    // 5. RESPUESTA EMPÁTICA SEGÚN EL MODO
    final responseText = _generateModeResponse(
      mode: mode,
      userInput: clean,
      lower: lower,
      observations: observations,
      summary: summary,
      conversationHistory: conversationHistory,
      reflectionStep: reflectionStep,
    );

    return HablaResponseResult(
      text: responseText,
      isEmergencyAlert: false,
      observations: observations,
      summary: summary,
    );
  }

  /// Devuelve la pregunta de reflexión para el paso dado (modo "reflexionar").
  String getReflectionQuestion(int step) {
    final idx = step.clamp(0, _reflectionQuestions.length - 1);
    return _reflectionQuestions[idx];
  }

  int get totalReflectionSteps => _reflectionQuestions.length;

  /// Crea un borrador de diario editable a partir de toda la sesión
  JournalEntry createJournalDraft({
    required String userId,
    required String sessionId,
    required List<String> userMessages,
    required List<EmotionalObservation> observations,
    required String mood,
  }) {
    final feelings = observations.map((o) => o.descriptor).toSet().join(', ');
    final allContext = userMessages.join(' ').trim();
    final firstMsg = userMessages.isNotEmpty ? userMessages.first : '';
    final lastMsg = userMessages.length > 1 ? userMessages.last : firstMsg;

    return JournalEntry(
      id: '',
      userId: userId,
      date: DateTime.now(),
      mood: mood,
      felt: feelings.isNotEmpty
          ? 'He sentido: $feelings.'
          : 'He necesitado parar y ordenar lo que sentía.',
      affected: firstMsg.isNotEmpty
          ? firstMsg
          : 'Lo que más me ha ocupado hoy.',
      understood: _deriveInsight(allContext, observations),
      nextSteps: lastMsg.isNotEmpty && lastMsg != firstMsg
          ? 'A raíz de "$lastMsg", quiero avanzar paso a paso.'
          : 'Descansar la mente y abordar una sola cosa con calma.',
      sessionId: sessionId,
    );
  }

  // ─── PRIVADOS ───────────────────────────────────────────────────────────────

  /// §11 spec: Detecta señales de riesgo (suicidio, autolesión, violencia, abuso)
  bool _detectRiskSignals(String lower) {
    const riskKeywords = [
      // Suicidio / autolesión
      'suicidarme', 'suicidio', 'suicidar', 'quitarme la vida',
      'no quiero vivir', 'acabar con mi vida', 'matarme', 'hacerme daño',
      'no vale la pena vivir', 'quiero desaparecer', 'acabar con todo ya',
      'autolesionarme', 'cortarme', 'lastimarme',
      // Violencia / peligro inmediato
      'me están pegando', 'me están amenazando', 'tengo miedo de que me hagan daño',
      'estoy en peligro', 'me va a agredir',
      // Abuso
      'me están maltratando', 'abuso', 'violencia en casa', 'me amenazan',
    ];

    for (final kw in riskKeywords) {
      if (lower.contains(kw)) return true;
    }
    return false;
  }

  String _getEmergencyResponse() {
    return 'Noto que estás pasando por un momento de dolor muy intenso. '
        'Tu vida y tu bienestar son lo más importante. Yo soy un asistente virtual '
        'y no puedo sustituir la atención médica o psicológica profesional.\n\n'
        'Por favor, no estás solo. Contacta de inmediato con una persona de '
        'confianza o con estos recursos gratuitos y confidenciales disponibles las 24 horas:\n\n'
        '📞 024 — Línea de atención a la conducta suicida (España, gratuita y 24h)\n'
        '📞 717 003 717 — Teléfono de la Esperanza\n'
        '🚨 112 — Servicios de Emergencias\n\n'
        'Pide ayuda ahora mismo. Mereces recibir apoyo.';
  }

  /// §7 spec: Detecta las categorías emocionales descriptivas. Nunca diagnostica.
  List<EmotionalObservation> _detectEmotionalObservations(String text, String lower) {
    final list = <EmotionalObservation>[];

    // Agobio / saturación / estrés
    if (_matchesAny(lower, ['agobio', 'agobiado', 'estrés', 'estresado', 'saturado', 'desbordado', 'agobiada'])) {
      list.add(EmotionalObservation(
        descriptor: 'Sensación de saturación o agobio',
        snippet: text,
        intensity: 'moderada',
      ));
    }

    // Preocupación
    if (_matchesAny(lower, ['preocupado', 'preocupada', 'preocupación', 'inquieto', 'inquieta', 'me preocupa', 'me preocupa mucho'])) {
      list.add(EmotionalObservation(
        descriptor: 'Preocupación expresada',
        snippet: text,
        intensity: 'moderada',
      ));
    }

    // Cansancio / agotamiento
    if (_matchesAny(lower, ['cansado', 'cansada', 'agotado', 'agotada', 'reventado', 'sin energía', 'no puedo más', 'sin fuerzas'])) {
      list.add(EmotionalObservation(
        descriptor: 'Cansancio o agotamiento expresado',
        snippet: text,
        intensity: 'moderada',
      ));
    }

    // Frustración / enfado
    if (_matchesAny(lower, ['enfadado', 'enfadada', 'rabia', 'molesto', 'molesta', 'harto', 'harta', 'bronca', 'irritado', 'irritada', 'frustrado', 'frustrada'])) {
      list.add(EmotionalObservation(
        descriptor: 'Frustración o enfado expresado',
        snippet: text,
        intensity: 'moderada',
      ));
    }

    // Tristeza / desánimo
    if (_matchesAny(lower, ['triste', 'desanimado', 'desanimada', 'llorar', 'pena', 'bajón', 'depre', 'vacío', 'vacía', 'sin ganas'])) {
      list.add(EmotionalObservation(
        descriptor: 'Tristeza o desánimo expresado',
        snippet: text,
        intensity: 'moderada',
      ));
    }

    // Confusión
    if (_matchesAny(lower, ['confundido', 'confundida', 'no sé qué hacer', 'no sé por dónde empezar', 'perdido', 'perdida', 'no entiendo', 'me bloqueo'])) {
      list.add(EmotionalObservation(
        descriptor: 'Confusión o bloqueo expresado',
        snippet: text,
        intensity: 'leve',
      ));
    }

    // Incertidumbre
    if (_matchesAny(lower, ['incertidumbre', 'no sé qué va a pasar', 'no sé qué esperar', 'miedo al futuro', 'inseguro', 'insegura', 'no sé si'])) {
      list.add(EmotionalObservation(
        descriptor: 'Incertidumbre o inseguridad expresada',
        snippet: text,
        intensity: 'leve',
      ));
    }

    // Ilusión / motivación / esperanza
    if (_matchesAny(lower, ['ilusionado', 'ilusionada', 'motivado', 'motivada', 'contento', 'contenta', 'ganas', 'emocionado', 'emocionada', 'esperanza', 'entusiasmado'])) {
      list.add(EmotionalObservation(
        descriptor: 'Motivación o ilusión expresada',
        snippet: text,
        intensity: 'leve',
      ));
    }

    return list;
  }

  bool _matchesAny(String lower, List<String> keywords) {
    return keywords.any((kw) => lower.contains(kw));
  }

  TalkSummary _buildSummary(
    String clean,
    String lower,
    List<EmotionalObservation> obs,
    List<dynamic> proposals,
  ) {
    final concern = obs.isNotEmpty
        ? obs.first.descriptor
        : 'Desahogo y claridad general';

    const control = 'Tus propias decisiones y el ritmo con el que decides afrontar el día.';
    const outControl = 'Las exigencias externas, lo que hagan los demás o situaciones imprevistas.';

    final pending = proposals.map<String>((p) => '${p.title}').toList();

    return TalkSummary(
      whatHappened: clean,
      howUserFeels: obs.isNotEmpty
          ? obs.map((e) => e.descriptor).join(', ')
          : 'Necesidad de desahogo',
      mainConcern: concern,
      whatInControl: control,
      whatOutOfControl: outControl,
      pendingItems: pending,
      reflectionQuestion: _reflectionQuestions[0],
    );
  }

  String _generateModeResponse({
    required String mode,
    required String userInput,
    required String lower,
    required List<EmotionalObservation> observations,
    required TalkSummary summary,
    required List<String> conversationHistory,
    required int reflectionStep,
  }) {
    switch (mode) {
      case 'desahogo':
        return _desahogResponse(lower, observations, conversationHistory.length);

      case 'ordenar':
        return _ordenarResponse(observations, summary);

      case 'reflexionar':
        return _reflexionarResponse(reflectionStep, userInput);

      case 'accion':
        return _accionResponse(summary, observations);

      default:
        return 'Estoy aquí para escucharte y ayudarte a poner orden en tus pensamientos. '
            'Cuéntamelo como te salga.';
    }
  }

  String _desahogResponse(String lower, List<EmotionalObservation> obs, int turn) {
    final hasObs = obs.isNotEmpty;
    final emotion = hasObs ? obs.first.descriptor.toLowerCase() : '';

    if (turn <= 1) {
      return 'Te escucho con calma. Tómate el tiempo que necesites; '
          'suéltalo todo sin prisa ni juicios.\n\n'
          '¿Hay algo más que quieras sacar de tu cabeza ahora mismo?';
    }

    if (hasObs && emotion.contains('cansancio')) {
      return 'Tiene mucho sentido sentirse así cuando se lleva tanto tiempo '
          'cargando con cosas. No tienes que resolverlo todo hoy.\n\n'
          '¿Qué es lo que más pesa ahora mismo?';
    }

    if (hasObs && emotion.contains('frustración')) {
      return 'Entiendo esa frustración. Es normal sentirla cuando las cosas '
          'no salen como esperamos o cuando otros no responden como quisiéramos.\n\n'
          '¿Quieres seguir contándome qué ha pasado?';
    }

    if (hasObs && emotion.contains('tristeza')) {
      return 'Gracias por compartirlo. La tristeza necesita espacio, '
          'no soluciones inmediatas.\n\n'
          'Estoy aquí. ¿Quieres seguir hablando de ello?';
    }

    final phrases = [
      'Sigo escuchándote. ¿Hay algo más en lo que quieras profundizar?',
      'Lo que me estás contando tiene mucho sentido. ¿Cómo te sientes ahora que lo has soltado?',
      'Gracias por la confianza. ¿Hay alguna parte de esto que te esté dando más vueltas?',
    ];
    return phrases[turn % phrases.length];
  }

  String _ordenarResponse(List<EmotionalObservation> obs, TalkSummary summary) {
    final buffer = StringBuffer('He escuchado esto atentamente:\n\n');

    if (obs.isNotEmpty) {
      buffer.write('• He notado: ${obs.map((e) => e.descriptor).join(', ')}.\n');
    }
    if (summary.pendingItems.isNotEmpty) {
      buffer.write('• Hay cosas prácticas mencionadas: ${summary.pendingItems.join(', ')}.\n');
    }
    if (obs.isEmpty && summary.pendingItems.isEmpty) {
      buffer.write('• Has compartido algo importante sobre cómo te sientes.\n');
    }

    buffer.write('\n¿Lo he entendido bien?');
    return buffer.toString();
  }

  String _reflexionarResponse(int step, String userInput) {
    if (userInput.trim().isNotEmpty) {
      final nextStep = (step + 1).clamp(0, _reflectionQuestions.length - 1);
      return 'Entendido. ${_reflectionQuestions[nextStep]}';
    }
    return _reflectionQuestions[step.clamp(0, _reflectionQuestions.length - 1)];
  }

  String _accionResponse(TalkSummary summary, List<EmotionalObservation> obs) {
    if (summary.pendingItems.isNotEmpty) {
      final items = summary.pendingItems.take(3).join(', ');
      return 'He detectado algunas cosas prácticas en lo que me has contado: '
          '$items.\n\n'
          '¿Quieres que las prepare para organizarlas en Ana, '
          'o prefieres descansar primero?';
    }

    if (obs.any((o) => o.descriptor.toLowerCase().contains('cansancio'))) {
      return 'Veo que estás bastante cansado/a. A veces la mejor acción '
          'es descansar de verdad.\n\n'
          'Si quisieras hacer algo pequeño, ¿cuál sería la cosa mínima '
          'que te haría sentir que has avanzado?';
    }

    return 'Para empezar con suavidad: ¿qué pequeña acción de solo 5 o 10 minutos '
        'crees que te daría algo de tranquilidad ahora?';
  }

  String _deriveInsight(String allText, List<EmotionalObservation> obs) {
    if (obs.any((o) => o.descriptor.toLowerCase().contains('saturación'))) {
      return 'Que cuando hay demasiadas cosas a la vez, necesito parar '
          'y ordenarlas una a una antes de agobiarme.';
    }
    if (obs.any((o) => o.descriptor.toLowerCase().contains('preocupación'))) {
      return 'Que la preocupación se hace más grande cuando se queda solo '
          'en la cabeza. Sacarla ayuda a verla con más claridad.';
    }
    if (obs.any((o) => o.descriptor.toLowerCase().contains('frustración'))) {
      return 'Que no siempre puedo controlar lo que pasa, pero sí cómo '
          'decido responder a ello.';
    }
    return 'Que tengo que ir paso a paso y enfocarme en lo que está en mi mano.';
  }
}
