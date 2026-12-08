import '../repositories/finance_repository.dart';

class DeleteFinanceEntryUseCase {
  final FinanceRepository repository;

  DeleteFinanceEntryUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteEntry(id);
  }
}
