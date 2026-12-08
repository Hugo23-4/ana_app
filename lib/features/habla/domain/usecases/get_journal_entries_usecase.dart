import '../entities/journal_entry.dart';
import '../repositories/habla_repository.dart';

class GetJournalEntriesUseCase {
  final HablaRepository repository;

  GetJournalEntriesUseCase(this.repository);

  Stream<List<JournalEntry>> call() {
    return repository.getJournalEntries();
  }
}
