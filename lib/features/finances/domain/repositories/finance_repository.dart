import '../entities/finance_entry.dart';

abstract class FinanceRepository {
  Stream<List<FinanceEntry>> getEntries();
  Future<List<FinanceEntry>> getEntriesOnce();
  Future<void> addEntry(FinanceEntry entry);
  Future<void> updateEntry(FinanceEntry entry);
  Future<void> deleteEntry(String id);
}
