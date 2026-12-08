import '../repositories/habla_repository.dart';

class DeleteJournalEntryUseCase {
  final HablaRepository repository;

  DeleteJournalEntryUseCase(this.repository);

  Future<void> call(String entryId) {
    return repository.deleteJournalEntry(entryId);
  }
}
