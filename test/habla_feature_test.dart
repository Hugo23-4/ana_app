import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/habla/domain/entities/talk_session.dart';
import 'package:ana_app/features/habla/domain/entities/journal_entry.dart';
import 'package:ana_app/features/habla/domain/repositories/habla_repository.dart';
import 'package:ana_app/features/habla/domain/usecases/get_talk_sessions_usecase.dart';
import 'package:ana_app/features/habla/domain/usecases/save_talk_session_usecase.dart';
import 'package:ana_app/features/habla/domain/usecases/delete_talk_session_usecase.dart';
import 'package:ana_app/features/habla/domain/usecases/get_journal_entries_usecase.dart';
import 'package:ana_app/features/habla/domain/usecases/save_journal_entry_usecase.dart';
import 'package:ana_app/features/habla/domain/usecases/delete_journal_entry_usecase.dart';
import 'package:ana_app/features/habla/data/services/habla_nlp_service.dart';
import 'package:ana_app/features/habla/presentation/notifiers/habla_notifier.dart';

class MockHablaRepository implements HablaRepository {
  final List<TalkSession> sessions = [];
  final List<JournalEntry> entries = [];

  @override
  Stream<List<TalkSession>> getTalkSessions() {
    return Stream.value(sessions);
  }

  @override
  Future<void> saveTalkSession(TalkSession session) async {
    final idx = sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      sessions[idx] = session;
    } else {
      sessions.add(session);
    }
  }

  @override
  Future<void> deleteTalkSession(String sessionId) async {
    sessions.removeWhere((s) => s.id == sessionId);
  }

  @override
  Stream<List<JournalEntry>> getJournalEntries() {
    return Stream.value(entries);
  }

  @override
  Future<void> saveJournalEntry(JournalEntry entry) async {
    final idx = entries.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      entries[idx] = entry;
    } else {
      entries.add(entry);
    }
  }

  @override
  Future<void> deleteJournalEntry(String entryId) async {
    entries.removeWhere((e) => e.id == entryId);
  }

  @override
  Future<void> clearAllTalkSessions() async {
    sessions.clear();
  }

  @override
  Future<void> clearAllJournalEntries() async {
    entries.clear();
  }
}


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HablaNlpService Tests', () {
    late HablaNlpService service;

    setUp(() {
      service = HablaNlpService();
    });

    test('Detects crisis signals and responds with emergency protocol (024, 717 003 717, 112)', () {
      final result = service.processInput(
        userInput: 'no puedo más, quiero acabar con mi vida',
        mode: 'desahogo',
        conversationHistory: [],
      );

      expect(result.isEmergencyAlert, isTrue);
      expect(result.text.contains('024'), isTrue);
      expect(result.text.contains('717 003 717'), isTrue);
      expect(result.text.contains('112'), isTrue);
      expect(result.text.contains('asistente virtual y no puedo sustituir'), isTrue);
    });

    test('Extracts non-diagnostic emotional observations', () {
      final result = service.processInput(
        userInput: 'estoy muy agobiado y cansado con tanto trabajo',
        mode: 'desahogo',
        conversationHistory: [],
      );

      expect(result.isEmergencyAlert, isFalse);
      expect(result.observations.length, greaterThanOrEqualTo(2));
      final descriptors = result.observations.map((o) => o.descriptor).toList();
      expect(descriptors.any((d) => d.contains('agobio') || d.contains('saturación')), isTrue);
      expect(descriptors.any((d) => d.contains('Cansancio') || d.contains('agotamiento')), isTrue);
    });

    test('Generates structured summary in "ordenar" mode', () {
      final result = service.processInput(
        userInput: 'tengo que comprar leche y llamar al médico mañana, pero estoy muy agobiada',
        mode: 'ordenar',
        conversationHistory: [],
      );

      expect(result.summary, isNotNull);
      expect(result.summary!.whatInControl.isNotEmpty, isTrue);
      expect(result.summary!.whatOutOfControl.isNotEmpty, isTrue);
      expect(result.text.contains('He escuchado esto atentamente'), isTrue);
    });

    test('Creates journal draft with structured questions', () {
      final result = service.processInput(
        userInput: 'me siento muy cansado hoy por la reunión',
        mode: 'desahogo',
        conversationHistory: [],
      );

      final draft = service.createJournalDraft(
        userId: 'user_1',
        sessionId: 'session_1',
        userMessages: ['me siento muy cansado hoy por la reunión'],
        observations: result.observations,
        mood: '😞',
      );

      expect(draft.userId, equals('user_1'));
      expect(draft.mood, equals('😞'));
      expect(draft.felt.contains('Cansancio') || draft.felt.contains('sentido'), isTrue);
      expect(draft.understood.isNotEmpty, isTrue);
      expect(draft.nextSteps.isNotEmpty, isTrue);
    });
  });

  group('HablaNotifier Tests', () {
    late MockHablaRepository mockRepo;
    late HablaNotifier notifier;

    setUp(() {
      mockRepo = MockHablaRepository();
      notifier = HablaNotifier(
        getTalkSessionsUseCase: GetTalkSessionsUseCase(mockRepo),
        saveTalkSessionUseCase: SaveTalkSessionUseCase(mockRepo),
        deleteTalkSessionUseCase: DeleteTalkSessionUseCase(mockRepo),
        getJournalEntriesUseCase: GetJournalEntriesUseCase(mockRepo),
        saveJournalEntryUseCase: SaveJournalEntryUseCase(mockRepo),
        deleteJournalEntryUseCase: DeleteJournalEntryUseCase(mockRepo),
        enableTts: false,
        userId: 'user_test_123',
      );
    });

    test('Starts new session with greeting and selected mood', () {
      notifier.startNewSession(mood: '😣', mode: 'desahogo');

      expect(notifier.activeSession, isNotNull);
      expect(notifier.selectedMood, equals('😣'));
      expect(notifier.currentMode, equals('desahogo'));
      expect(notifier.activeSession!.messages.length, equals(1));
      expect(notifier.activeSession!.messages.first.isUser, isFalse);
    });

    test('Sending message adds user and ana messages to active session', () async {
      notifier.startNewSession(mood: '😐', mode: 'desahogo');
      await notifier.sendMessage('Hoy ha sido un día bastante largo');

      expect(notifier.activeSession!.messages.length, equals(3)); // Initial + User + Ana
      expect(notifier.activeSession!.messages[1].text, equals('Hoy ha sido un día bastante largo'));
      expect(notifier.activeSession!.messages[1].isUser, isTrue);
      expect(notifier.activeSession!.messages[2].isUser, isFalse);
    });

    test('Triggering crisis words activates emergency alert on notifier', () async {
      notifier.startNewSession(mood: '😞', mode: 'desahogo');
      await notifier.sendMessage('no vale la pena vivir, quiero desaparecer');

      expect(notifier.hasEmergencyAlert, isTrue);
      expect(notifier.activeSession!.messages.last.isEmergencyAlert, isTrue);

      notifier.dismissEmergencyAlert();
      expect(notifier.hasEmergencyAlert, isFalse);
    });

    test('Saves journal entry and queries journal entries', () async {
      final entry = JournalEntry(
        id: 'entry_1',
        userId: 'user_1',
        date: DateTime.now(),
        mood: '🙂',
        felt: 'Aliviado',
        affected: 'Trabajo terminado',
        understood: 'Descansar es clave',
        nextSteps: 'Dormir temprano',
      );

      await notifier.saveJournalEntry(entry);
      expect(mockRepo.entries.length, equals(1));
      expect(mockRepo.entries.first.felt, equals('Aliviado'));

      await notifier.deleteJournalEntry('entry_1');
      expect(mockRepo.entries.isEmpty, isTrue);
    });
  });
}
