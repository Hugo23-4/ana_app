import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/automation_rule.dart';
import '../../domain/repositories/automation_repository.dart';
import '../models/automation_rule_model.dart';

class AutomationRepositoryImpl implements AutomationRepository {
  final FirebaseFirestore? _customFirestore;
  final FirebaseAuth? _customAuth;

  AutomationRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _customFirestore = firestore,
        _customAuth = auth;

  FirebaseFirestore get _firestore => _customFirestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  String get _currentUserId {
    try {
      return _auth.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  CollectionReference get _rulesCollection => _firestore.collection('automation_rules');
  CollectionReference get _logsCollection => _firestore.collection('automation_logs');

  static List<AutomationRule> get defaultRules => [
        AutomationRule(
          id: 'rule_weekly_review',
          title: 'Resumen dominical de la semana',
          description: 'Todos los domingos a las 20:00 prepara la revisión semanal y detecta tareas estancadas (§25).',
          triggerType: AutomationTriggerType.scheduledTime,
          actionType: AutomationActionType.weeklyReview,
          isEnabled: true,
          requiresConfirmation: true,
          triggerCondition: 'Domingos a las 20:00',
          createdAt: DateTime(2026, 1, 1),
        ),
        AutomationRule(
          id: 'rule_meeting_prep',
          title: 'Preparación previa de reuniones',
          description: 'Si tienes un evento con "reunión" mañana, propone un recordatorio para preparar el material (§25).',
          triggerType: AutomationTriggerType.eventBefore,
          actionType: AutomationActionType.createPrepReminder,
          isEnabled: true,
          requiresConfirmation: true,
          triggerCondition: 'Víspera de eventos de tipo reunión',
          createdAt: DateTime(2026, 1, 1),
        ),
        AutomationRule(
          id: 'rule_rest_after_focus',
          title: 'Pausa reparadora tras Focus',
          description: 'Al acumular 50 min de concentración en Focus, Ana sugiere un descanso de 20 min (§18).',
          triggerType: AutomationTriggerType.focusAccumulated,
          actionType: AutomationActionType.suggestRestBreak,
          isEnabled: true,
          requiresConfirmation: false,
          triggerCondition: 'Tras 50 minutos de concentración',
          createdAt: DateTime(2026, 1, 1),
        ),
        AutomationRule(
          id: 'rule_shopping_finance',
          title: 'Puente Compra ➔ Finanzas',
          description: 'Al comprar un artículo con precio estimado, propone crear el gasto correspondiente (§15).',
          triggerType: AutomationTriggerType.shoppingBought,
          actionType: AutomationActionType.proposeFinanceExpense,
          isEnabled: true,
          requiresConfirmation: true,
          triggerCondition: 'Al marcar un artículo de compra como comprado',
          createdAt: DateTime(2026, 1, 1),
        ),
        AutomationRule(
          id: 'rule_morning_briefing',
          title: 'Briefing matutino interactivo',
          description: 'A las 08:30 presenta el resumen del día con eventos y tarea clave en Today Dashboard (§7).',
          triggerType: AutomationTriggerType.scheduledTime,
          actionType: AutomationActionType.dailyBriefing,
          isEnabled: true,
          requiresConfirmation: false,
          triggerCondition: 'Diariamente a las 08:30',
          createdAt: DateTime(2026, 1, 1),
        ),
      ];

  @override
  Stream<List<AutomationRule>> getRules() {
    if (_currentUserId.isEmpty) {
      return Stream.value(defaultRules);
    }

    return _rulesCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return defaultRules;
      }
      return snapshot.docs.map((doc) => AutomationRuleModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<void> saveRule(AutomationRule rule) async {
    if (_currentUserId.isEmpty) return;

    final docRef = rule.id.isNotEmpty && !rule.id.startsWith('rule_')
        ? _rulesCollection.doc(rule.id)
        : _rulesCollection.doc();

    final model = AutomationRuleModel(
      id: docRef.id,
      title: rule.title,
      description: rule.description,
      triggerType: rule.triggerType,
      actionType: rule.actionType,
      isEnabled: rule.isEnabled,
      requiresConfirmation: rule.requiresConfirmation,
      triggerCondition: rule.triggerCondition,
      lastTriggeredAt: rule.lastTriggeredAt,
      createdAt: rule.createdAt,
    );

    await docRef.set(model.toFirestore(userId: _currentUserId));
  }

  @override
  Future<void> toggleRule(String ruleId, bool isEnabled) async {
    if (_currentUserId.isEmpty) return;

    final query = await _rulesCollection
        .where('userId', isEqualTo: _currentUserId)
        .where(FieldPath.documentId, isEqualTo: ruleId)
        .get();

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({'isEnabled': isEnabled});
    } else {
      // Si era una regla por defecto, la inicializa en Firestore con el estado actualizado
      final defaultRule = defaultRules.firstWhere((r) => r.id == ruleId, orElse: () => defaultRules.first);
      await saveRule(defaultRule.copyWith(isEnabled: isEnabled));
    }
  }

  @override
  Future<void> deleteRule(String ruleId) async {
    if (_currentUserId.isEmpty) return;
    await _rulesCollection.doc(ruleId).delete();
  }

  @override
  Stream<List<AutomationLogEntry>> getLogs() {
    if (_currentUserId.isEmpty) {
      return Stream.value([]);
    }

    return _logsCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AutomationLogEntryModel.fromFirestore(doc))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  @override
  Future<void> addLogEntry(AutomationLogEntry entry) async {
    if (_currentUserId.isEmpty) return;

    final docRef = _logsCollection.doc();
    final model = AutomationLogEntryModel(
      id: docRef.id,
      ruleId: entry.ruleId,
      ruleTitle: entry.ruleTitle,
      message: entry.message,
      timestamp: entry.timestamp,
      wasAcceptedByUser: entry.wasAcceptedByUser,
    );

    await docRef.set(model.toFirestore(userId: _currentUserId));
  }

  @override
  Future<void> clearLogs() async {
    if (_currentUserId.isEmpty) return;

    final snap = await _logsCollection.where('userId', isEqualTo: _currentUserId).get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}
