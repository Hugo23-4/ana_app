import '../entities/journal_entry.dart';
import '../repositories/habla_repository.dart';

class SaveJournalEntryUseCase {
  final HablaRepository repository;

  SaveJournalEntryUseCase(this.repository);

  Future<void> call(JournalEntry entry) {
    return repository.saveJournalEntry(entry);
  }
}
