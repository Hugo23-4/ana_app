import '../entities/finance_entry.dart';
import '../repositories/finance_repository.dart';

class UpdateFinanceEntryUseCase {
  final FinanceRepository repository;

  UpdateFinanceEntryUseCase(this.repository);

  Future<void> call(FinanceEntry entry) {
    return repository.updateEntry(entry);
  }
}
