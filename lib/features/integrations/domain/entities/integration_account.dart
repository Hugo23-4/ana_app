/// Tipos de integraciones externas disponibles en Ana (§24 del Roadmap).
enum IntegrationType {
  googleCalendar,
  appleCalendar,
  outlook,
  weather,
  news,
  notion,
  todoist,
}

/// Cuenta o servicio externo conectado con principio de consentimiento explícito.
class IntegrationAccount {
  final String id;
  final String name;
  final IntegrationType type;
  final String description;
  final String iconEmoji;
  final bool isConnected;
  final List<String> permissions;
  final DateTime? lastSyncedAt;

  const IntegrationAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.iconEmoji,
    this.isConnected = false,
    this.permissions = const [],
    this.lastSyncedAt,
  });

  IntegrationAccount copyWith({
    String? id,
    String? name,
    IntegrationType? type,
    String? description,
    String? iconEmoji,
    bool? isConnected,
    List<String>? permissions,
    DateTime? lastSyncedAt,
  }) {
    return IntegrationAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      isConnected: isConnected ?? this.isConnected,
      permissions: permissions ?? this.permissions,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}
