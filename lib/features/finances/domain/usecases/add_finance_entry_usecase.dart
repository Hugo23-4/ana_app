import '../entities/finance_entry.dart';
import '../repositories/finance_repository.dart';

class AddFinanceEntryUseCase {
  final FinanceRepository repository;

  AddFinanceEntryUseCase(this.repository);

  Future<void> call(FinanceEntry entry) {
    return repository.addEntry(entry);
  }
}
