import '../entities/talk_session.dart';
import '../entities/journal_entry.dart';

abstract class HablaRepository {
  Stream<List<TalkSession>> getTalkSessions();
  Future<void> saveTalkSession(TalkSession session);
  Future<void> deleteTalkSession(String sessionId);

  Stream<List<JournalEntry>> getJournalEntries();
  Future<void> saveJournalEntry(JournalEntry entry);
  Future<void> deleteJournalEntry(String entryId);

  Future<void> clearAllTalkSessions();
  Future<void> clearAllJournalEntries();
}

