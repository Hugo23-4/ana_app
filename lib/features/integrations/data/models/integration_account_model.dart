import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/integration_account.dart';

class IntegrationAccountModel extends IntegrationAccount {
  const IntegrationAccountModel({
    required super.id,
    required super.name,
    required super.type,
    required super.description,
    required super.iconEmoji,
    super.isConnected = false,
    super.permissions = const [],
    super.lastSyncedAt,
  });

  factory IntegrationAccountModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return IntegrationAccountModel(
      id: doc.id,
      name: data['name'] ?? '',
      type: IntegrationType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => IntegrationType.googleCalendar,
      ),
      description: data['description'] ?? '',
      iconEmoji: data['iconEmoji'] ?? '🔌',
      isConnected: data['isConnected'] ?? false,
      permissions: List<String>.from(data['permissions'] ?? []),
      lastSyncedAt: (data['lastSyncedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory IntegrationAccountModel.fromEntity(IntegrationAccount account) {
    return IntegrationAccountModel(
      id: account.id,
      name: account.name,
      type: account.type,
      description: account.description,
      iconEmoji: account.iconEmoji,
      isConnected: account.isConnected,
      permissions: account.permissions,
      lastSyncedAt: account.lastSyncedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'type': type.name,
      'description': description,
      'iconEmoji': iconEmoji,
      'isConnected': isConnected,
      'permissions': permissions,
      'lastSyncedAt': lastSyncedAt != null ? Timestamp.fromDate(lastSyncedAt!) : null,
    };
  }
}
