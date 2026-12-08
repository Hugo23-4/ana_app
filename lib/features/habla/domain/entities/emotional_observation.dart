class EmotionalObservation {
  final String descriptor; // e.g. "preocupación", "estrés expresado", "cansancio expresado", "frustración", "motivación"
  final String snippet;
  final String intensity; // 'leve', 'moderada', 'intensa'

  const EmotionalObservation({
    required this.descriptor,
    required this.snippet,
    this.intensity = 'moderada',
  });
}
