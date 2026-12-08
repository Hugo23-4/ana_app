import '../entities/finance_entry.dart';
import '../repositories/finance_repository.dart';

class GetFinanceEntriesUseCase {
  final FinanceRepository repository;

  GetFinanceEntriesUseCase(this.repository);

  Stream<List<FinanceEntry>> call() {
    return repository.getEntries();
  }
}
