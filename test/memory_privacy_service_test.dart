import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ana_app/core/services/memory_privacy_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MemoryPrivacyService Tests (Sections 13 & 28 Memory, Privacy & Data Portability)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loadSettings provides robust defaults for App and Assistant Memory', () async {
      final settings = await MemoryPrivacyService.loadSettings();

      expect(settings[MemoryPrivacyService.keyPushToTalk], isTrue);
      expect(settings[MemoryPrivacyService.keyTtsSpeed], 0.85);
      expect(settings[MemoryPrivacyService.keyConciseStyle], isFalse);
      expect(settings[MemoryPrivacyService.keyAllowBridge], isTrue);
      expect(settings[MemoryPrivacyService.keyHablaEphemeral], isFalse);
      expect(settings[MemoryPrivacyService.keyAssistantMemories], isA<List>());
    });

    test('addAssistantMemory, removeAssistantMemory, and clearAssistantMemories manage learned facts transparently', () async {
      final updated1 = await MemoryPrivacyService.addAssistantMemory('Trabajo los viernes por la tarde');
      expect(updated1.contains('Trabajo los viernes por la tarde'), isTrue);

      final updated2 = await MemoryPrivacyService.addAssistantMemory('Objetivo 2026: Correr maratón');
      expect(updated2.length, greaterThanOrEqualTo(2));

      final indexToRemove = updated2.indexOf('Trabajo los viernes por la tarde');
      final updated3 = await MemoryPrivacyService.removeAssistantMemory(indexToRemove);
      expect(updated3.contains('Trabajo los viernes por la tarde'), isFalse);

      await MemoryPrivacyService.clearAssistantMemories();
      final fresh = await MemoryPrivacyService.loadSettings();
      expect(fresh[MemoryPrivacyService.keyAssistantMemories], isEmpty);
    });

    test('exportUserDataJson generates valid and structured JSON export', () {
      final jsonStr = MemoryPrivacyService.exportUserDataJson(
        userId: 'user_123',
        tasks: [
          {'id': 't1', 'title': 'Estudiar'}
        ],
        shoppingItems: [
          {'id': 's1', 'name': 'Leche', 'price': 1.20}
        ],
        finances: [
          {'id': 'f1', 'amount': 15.0}
        ],
        events: [
          {'id': 'e1', 'title': 'Reunión'}
        ],
        notes: [
          {'id': 'n1', 'title': 'Ideas'}
        ],
        projects: [
          {'id': 'p1', 'title': 'Viaje'}
        ],
        journalEntries: [
          {'id': 'j1', 'mood': '🙂'}
        ],
        focusStats: {
          'totalMinutes': 75,
          'points': 450,
        },
      );

      final decoded = json.decode(jsonStr) as Map<String, dynamic>;
      expect(decoded['userId'], 'user_123');
      expect(decoded['summary']['totalTasks'], 1);
      expect(decoded['summary']['totalShoppingItems'], 1);
      expect(decoded['summary']['totalFinances'], 1);
      expect(decoded['summary']['totalEvents'], 1);
      expect(decoded['summary']['totalNotes'], 1);
      expect(decoded['summary']['totalProjects'], 1);
      expect(decoded['summary']['totalJournalEntries'], 1);
      expect(decoded['focus']['totalMinutes'], 75);
    });
  });
}
