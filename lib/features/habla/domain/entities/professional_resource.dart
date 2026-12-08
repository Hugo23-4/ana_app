/// Entidad que representa un recurso de ayuda profesional (línea de crisis,
/// servicio de salud mental, directorio de psicólogos, etc.).
/// Solo contiene datos descriptivos: NO diagnostica ni recomienda tratamiento.
class ProfessionalResource {
  final String id;
  final String countryCode; // ISO 3166-1 alpha-2 (ej. 'ES', 'MX', 'US')
  final String name;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final String description;
  final ResourceCategory category;
  final bool is24h;
  final bool isFree;
  final List<String> tags; // ['crisis', 'ansiedad', 'duelo', ...]

  const ProfessionalResource({
    required this.id,
    required this.countryCode,
    required this.name,
    this.phone,
    this.whatsapp,
    this.website,
    required this.description,
    required this.category,
    this.is24h = false,
    this.isFree = true,
    this.tags = const [],
  });
}

enum ResourceCategory {
  crisisLine,    // Línea de crisis o emergencia
  mentalHealth,  // Centro/servicio de salud mental
  therapy,       // Directorio de psicólogos/terapeutas
  support,       // Grupo de apoyo o comunidad
  information,   // Recurso informativo o educativo
}

extension ResourceCategoryLabel on ResourceCategory {
  String get label {
    switch (this) {
      case ResourceCategory.crisisLine:
        return 'Línea de crisis';
      case ResourceCategory.mentalHealth:
        return 'Salud mental';
      case ResourceCategory.therapy:
        return 'Terapia';
      case ResourceCategory.support:
        return 'Apoyo';
      case ResourceCategory.information:
        return 'Información';
    }
  }

  String get emoji {
    switch (this) {
      case ResourceCategory.crisisLine:
        return '🚨';
      case ResourceCategory.mentalHealth:
        return '🏥';
      case ResourceCategory.therapy:
        return '🧠';
      case ResourceCategory.support:
        return '🤝';
      case ResourceCategory.information:
        return '📖';
    }
  }
}
