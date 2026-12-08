/// Utilidad de limpieza y normalización fonética / textual
/// para transcripciones de reconocimiento de voz en español.
class SpeechTextSanitizer {
  SpeechTextSanitizer._();

  static final RegExp _wakeWordRegex = RegExp(
    r'^(?:(?:hola|oye|mira|por favor)\s+)?ana\b[\s,.:;!¡?¿]*(?:por favor[\s,.:;!¡?¿]*)?',
    caseSensitive: false,
  );

  static final RegExp _leadingFillersRegex = RegExp(
    r'^(?:(?:eh+|mmm+|este+|bueno)\b[\s,.:;]*)+',
    caseSensitive: false,
  );

  /// Limpia comandos destinados al Asistente y al motor de intenciones.
  /// Elimina saludos o invocaciones como "Ana,", "Oye Ana, recuérdame..."
  /// y normaliza el espaciado y mayúscula inicial.
  static String sanitizeCommand(String raw) {
    if (raw.trim().isEmpty) return '';

    String cleaned = raw.trim();

    // Eliminar invocación inicial
    cleaned = cleaned.replaceFirst(_wakeWordRegex, '').trim();

    // Eliminar muletillas iniciales
    cleaned = cleaned.replaceFirst(_leadingFillersRegex, '').trim();

    // Re-limpiar si tras la muletilla volvía a repetir invocación
    cleaned = cleaned.replaceFirst(_wakeWordRegex, '').trim();

    if (cleaned.isEmpty) return '';

    // Normalizar espacios múltiples
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    // Asegurar mayúscula en primera letra
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  /// Procesa textos en modo dictado continuo (para H.A.B.L.A., Notas o Diario),
  /// convirtiendo comandos de puntuación hablada ("coma", "punto", "salto de línea")
  /// en sus respectivos signos tipográficos.
  static String sanitizeDictation(String raw) {
    if (raw.trim().isEmpty) return '';

    String text = raw;

    // Saltos y párrafos
    text = text.replaceAll(RegExp(r'\bpunto\s+y\s+aparte\b', caseSensitive: false), '.\n\n');
    text = text.replaceAll(RegExp(r'\b(?:punto\s+y\s+seguido|punto\s+seguido)\b', caseSensitive: false), '. ');
    text = text.replaceAll(RegExp(r'\b(?:nueva\s+l[ií]nea|salto\s+de\s+l[ií]nea)\b', caseSensitive: false), '\n');

    // Signos de puntuación
    text = text.replaceAll(RegExp(r'\bpunto\s+y\s+coma\b', caseSensitive: false), ';');
    text = text.replaceAll(RegExp(r'\bdos\s+puntos\b', caseSensitive: false), ':');
    text = text.replaceAll(RegExp(r'\bcoma\b', caseSensitive: false), ',');
    text = text.replaceAll(RegExp(r'\bpunto\s+final\b', caseSensitive: false), '.');
    text = text.replaceAll(RegExp(r'\bsigno\s+de\s+interrogaci[oó]n\b', caseSensitive: false), '?');
    text = text.replaceAll(RegExp(r'\bsigno\s+de\s+exclamaci[oó]n\b', caseSensitive: false), '!');

    // Puntos sueltos que puedan haber sido dictados como palabra "punto"
    text = text.replaceAll(RegExp(r'\s+\bpunto\b(?:\s+|$)', caseSensitive: false), '. ');

    // Limpiar espacios previos a signos de puntuación: "hola , mundo" -> "hola, mundo"
    text = text.replaceAllMapped(RegExp(r'\s+([,.:;?!])'), (m) => m[1]!);

    // Limpiar espacios múltiples manteniendo saltos de línea
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');

    // Asegurar espacio después de coma, punto y coma, o dos puntos si no lo hay
    text = text.replaceAllMapped(RegExp(r'([,;:])([^\s\d])'), (m) => '${m[1]} ${m[2]}');

    // Capitalizar tras punto o inicio de texto
    final buffer = StringBuffer();
    bool capitalizeNext = true;

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (capitalizeNext && RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ]').hasMatch(char)) {
        buffer.write(char.toUpperCase());
        capitalizeNext = false;
      } else {
        buffer.write(char);
        if (char == '.' || char == '?' || char == '!' || char == '\n') {
          capitalizeNext = true;
        }
      }
    }

    return buffer.toString().trim();
  }

  /// Comprueba si el texto dictado es una confirmación afirmativa
  /// para acciones pendientes o propuestas de Ana.
  static bool isAffirmative(String text) {
    final clean = text.trim().toLowerCase();
    final affirmatives = [
      'sí',
      'si',
      'sí por favor',
      'si por favor',
      'confirmo',
      'confirmar',
      'guarda',
      'guardar',
      'añade',
      'añadir',
      'vale',
      'de acuerdo',
      'correcto',
      'adelante',
      'dale',
      'ok',
      'okay',
      'perfecto',
      'hecho',
    ];

    if (affirmatives.contains(clean)) return true;

    return clean.startsWith('sí,') ||
        clean.startsWith('si,') ||
        clean.startsWith('confirmo') ||
        clean.startsWith('adelante') ||
        clean.startsWith('guárdalo') ||
        clean.startsWith('guardalo');
  }

  /// Comprueba si el texto dictado es un rechazo o cancelación.
  static bool isNegative(String text) {
    final clean = text.trim().toLowerCase();
    final negatives = [
      'no',
      'cancela',
      'cancelar',
      'descarta',
      'descartar',
      'elimina',
      'eliminar',
      'borra',
      'borrar',
      'olvídalo',
      'olvidalo',
      'nada',
      'déjalo',
      'dejalo',
      'no gracias',
    ];

    if (negatives.contains(clean)) return true;

    return clean.startsWith('no,') ||
        clean.startsWith('cancela') ||
        clean.startsWith('descarta') ||
        clean.startsWith('olvida');
  }
}
