/// Tipos de bloques soportados en el editor nativo estilo Notion.
enum NotionBlockType {
  paragraph, // Texto estándar
  heading1,  // # Título 1
  heading2,  // ## Título 2
  heading3,  // ### Título 3
  todo,      // [ ] Tarea con checkbox
  bullet,    // • Lista de viñetas
  numbered,  // 1. Lista numerada
  callout,   // 💡 Cuadro destacado con emoji
  quote,     // > Cita
  divider,   // --- Separador horizontal
}

/// Extensión de ayuda para iconos y etiquetas de bloques
extension NotionBlockTypeMeta on NotionBlockType {
  String get label {
    switch (this) {
      case NotionBlockType.paragraph:
        return 'Texto';
      case NotionBlockType.heading1:
        return 'Encabezado 1';
      case NotionBlockType.heading2:
        return 'Encabezado 2';
      case NotionBlockType.heading3:
        return 'Encabezado 3';
      case NotionBlockType.todo:
        return 'Tarea To-Do';
      case NotionBlockType.bullet:
        return 'Lista con viñetas';
      case NotionBlockType.numbered:
        return 'Lista numerada';
      case NotionBlockType.callout:
        return 'Destacado';
      case NotionBlockType.quote:
        return 'Cita';
      case NotionBlockType.divider:
        return 'Divisor';
    }
  }

  String get iconEmoji {
    switch (this) {
      case NotionBlockType.paragraph:
        return '📝';
      case NotionBlockType.heading1:
        return 'H1';
      case NotionBlockType.heading2:
        return 'H2';
      case NotionBlockType.heading3:
        return 'H3';
      case NotionBlockType.todo:
        return '☑️';
      case NotionBlockType.bullet:
        return '•';
      case NotionBlockType.numbered:
        return '1.';
      case NotionBlockType.callout:
        return '💡';
      case NotionBlockType.quote:
        return '💬';
      case NotionBlockType.divider:
        return '➖';
    }
  }
}

/// Entidad pura que representa un bloque individual de contenido en una página Notion.
class NotionBlock {
  final String id;
  final NotionBlockType type;
  final String content;
  final bool isChecked;
  final String? calloutEmoji;

  const NotionBlock({
    required this.id,
    required this.type,
    this.content = '',
    this.isChecked = false,
    this.calloutEmoji,
  });

  NotionBlock copyWith({
    String? id,
    NotionBlockType? type,
    String? content,
    bool? isChecked,
    String? calloutEmoji,
  }) {
    return NotionBlock(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      isChecked: isChecked ?? this.isChecked,
      calloutEmoji: calloutEmoji ?? this.calloutEmoji,
    );
  }
}

