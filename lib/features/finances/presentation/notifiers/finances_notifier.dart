import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/finance_entry.dart';
import '../../domain/usecases/get_finance_entries_usecase.dart';
import '../../domain/usecases/add_finance_entry_usecase.dart';
import '../../domain/usecases/update_finance_entry_usecase.dart';
import '../../domain/usecases/delete_finance_entry_usecase.dart';

class FinancesNotifier extends ChangeNotifier {
  final GetFinanceEntriesUseCase getFinanceEntriesUseCase;
  final AddFinanceEntryUseCase addFinanceEntryUseCase;
  final UpdateFinanceEntryUseCase updateFinanceEntryUseCase;
  final DeleteFinanceEntryUseCase deleteFinanceEntryUseCase;

  List<FinanceEntry> _entries = [];
  bool _isLoading = true;
  StreamSubscription<List<FinanceEntry>>? _subscription;

  List<FinanceEntry> get entries => _entries;
  bool get isLoading => _isLoading;

  FinancesNotifier({
    required this.getFinanceEntriesUseCase,
    required this.addFinanceEntryUseCase,
    required this.updateFinanceEntryUseCase,
    required this.deleteFinanceEntryUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getFinanceEntriesUseCase().listen((entryList) {
      _entries = entryList;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addEntry(FinanceEntry entry) async {
    await addFinanceEntryUseCase(entry);
  }

  Future<void> updateEntry(FinanceEntry entry) async {
    await updateFinanceEntryUseCase(entry);
  }

  Future<void> deleteEntry(String id) async {
    await deleteFinanceEntryUseCase(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
