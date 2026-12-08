import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../models/shopping_item_model.dart';

class ShoppingRepositoryImpl implements ShoppingRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _itemsCollection() {
    final uid = _auth.currentUser?.uid ?? 'guest_user';
    // shopping_lists / <uid> / items
    return _db.collection('shopping_lists').doc(uid).collection('items');
  }

  @override
  Stream<List<ShoppingItem>> getPendingItems() {
    return _itemsCollection()
        .snapshots()
        .map((snap) {
          final items = snap.docs
              .map((d) => ShoppingItemModel.fromSnapshot(d))
              .where((item) => !item.isBought)
              .toList();
          items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          return items;
        });
  }

  @override
  Stream<List<ShoppingItem>> getPurchasedItems() {
    return _itemsCollection()
        .snapshots()
        .map((snap) {
          final items = snap.docs
              .map((d) => ShoppingItemModel.fromSnapshot(d))
              .where((item) => item.isBought)
              .toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  @override
  Future<void> addItem(ShoppingItem item) async {
    await _itemsCollection().add({
      'name': item.name,
      'quantity': item.quantity,
      if (item.price != null) 'price': item.price,
      'note': item.note,
      'category': item.category,
      'isBought': false,
      'isRecurring': item.isRecurring,
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<void> updateItem(ShoppingItem item) {
    return _itemsCollection().doc(item.id).update({
      'name': item.name,
      'quantity': item.quantity,
      'price': item.price,
      'note': item.note,
      'category': item.category,
      'isRecurring': item.isRecurring,
    });
  }

  @override
  Future<void> deleteItem(String id) {
    return _itemsCollection().doc(id).delete();
  }

  @override
  Future<void> toggleBought(String id) async {
    final doc = _itemsCollection().doc(id);
    DocumentSnapshot<Map<String, dynamic>> snap;
    try {
      snap = await doc.get(const GetOptions(source: Source.cache));
    } catch (_) {
      snap = await doc.get();
    }
    final data = snap.data();
    final current = data?['isBought'] as bool? ?? false;
    await doc.update({'isBought': !current});
  }

  @override
  Future<void> toggleRecurring(String id) async {
    final doc = _itemsCollection().doc(id);
    DocumentSnapshot<Map<String, dynamic>> snap;
    try {
      snap = await doc.get(const GetOptions(source: Source.cache));
    } catch (_) {
      snap = await doc.get();
    }
    final data = snap.data();
    final current = data?['isRecurring'] as bool? ?? false;
    await doc.update({'isRecurring': !current});
  }
}
