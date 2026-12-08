import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/finance_entry.dart';
import '../../domain/repositories/finance_repository.dart';
import '../models/finance_entry_model.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest_user';

  CollectionReference<Map<String, dynamic>> get _financesRef =>
      _db.collection('finanzas');

  @override
  Stream<List<FinanceEntry>> getEntries() {
    if (_userId.isEmpty) return Stream.value([]);
    return _financesRef
        .where('userId', isEqualTo: _userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FinanceEntryModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  @override
  Future<List<FinanceEntry>> getEntriesOnce() async {
    if (_userId.isEmpty) return [];
    final snapshot = await _financesRef
        .where('userId', isEqualTo: _userId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => FinanceEntryModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<void> addEntry(FinanceEntry entry) async {
    if (_userId.isEmpty) return;
    final model = FinanceEntryModel.fromEntity(entry.copyWith(userId: _userId));
    await _financesRef.add(model.toMap());
  }

  @override
  Future<void> updateEntry(FinanceEntry entry) async {
    final model = FinanceEntryModel.fromEntity(entry);
    await _financesRef.doc(entry.id).update(model.toMap());
  }

  @override
  Future<void> deleteEntry(String id) async {
    await _financesRef.doc(id).delete();
  }
}
