import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/automation_rule.dart';

class AutomationRuleModel extends AutomationRule {
  const AutomationRuleModel({
    required super.id,
    required super.title,
    required super.description,
    required super.triggerType,
    required super.actionType,
    super.isEnabled,
    super.requiresConfirmation,
    required super.triggerCondition,
    super.lastTriggeredAt,
    required super.createdAt,
  });

  factory AutomationRuleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return AutomationRuleModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      triggerType: AutomationTriggerType.values.firstWhere(
        (e) => e.name == data['triggerType'],
        orElse: () => AutomationTriggerType.scheduledTime,
      ),
      actionType: AutomationActionType.values.firstWhere(
        (e) => e.name == data['actionType'],
        orElse: () => AutomationActionType.weeklyReview,
      ),
      isEnabled: data['isEnabled'] ?? true,
      requiresConfirmation: data['requiresConfirmation'] ?? true,
      triggerCondition: data['triggerCondition'] ?? '',
      lastTriggeredAt: data['lastTriggeredAt'] != null
          ? (data['lastTriggeredAt'] as Timestamp).toDate()
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore({required String userId}) {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'triggerType': triggerType.name,
      'actionType': actionType.name,
      'isEnabled': isEnabled,
      'requiresConfirmation': requiresConfirmation,
      'triggerCondition': triggerCondition,
      'lastTriggeredAt': lastTriggeredAt != null ? Timestamp.fromDate(lastTriggeredAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class AutomationLogEntryModel extends AutomationLogEntry {
  const AutomationLogEntryModel({
    required super.id,
    required super.ruleId,
    required super.ruleTitle,
    required super.message,
    required super.timestamp,
    super.wasAcceptedByUser,
  });

  factory AutomationLogEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return AutomationLogEntryModel(
      id: doc.id,
      ruleId: data['ruleId'] ?? '',
      ruleTitle: data['ruleTitle'] ?? '',
      message: data['message'] ?? '',
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      wasAcceptedByUser: data['wasAcceptedByUser'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore({required String userId}) {
    return {
      'userId': userId,
      'ruleId': ruleId,
      'ruleTitle': ruleTitle,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
      'wasAcceptedByUser': wasAcceptedByUser,
    };
  }
}
