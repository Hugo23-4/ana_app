import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/shopping_item.dart';

class ShoppingItemModel extends ShoppingItem {
  ShoppingItemModel({
    required super.id,
    required super.name,
    required super.quantity,
    super.price,
    super.note = '',
    super.category = 'Otros',
    super.isBought = false,
    super.isRecurring = false,
    required super.createdAt,
  });

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  /// Crea un [ShoppingItemModel] a partir de un [DocumentSnapshot] de Firestore.
  factory ShoppingItemModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?; 
    final map = data ?? <String, dynamic>{};
    return ShoppingItemModel(
      id: doc.id,
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 1) is int ? map['quantity'] : int.tryParse(map['quantity'].toString()) ?? 1,
      price: (map['price'] as num?)?.toDouble(),
      note: map['note'] ?? '',
      category: map['category'] ?? 'Otros',
      isBought: map['isBought'] ?? false,
      isRecurring: map['isRecurring'] ?? false,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  /// Crea un [ShoppingItemModel] desde un [ShoppingItem] de dominio.
  factory ShoppingItemModel.fromEntity(ShoppingItem item) {
    return ShoppingItemModel(
      id: item.id,
      name: item.name,
      quantity: item.quantity,
      price: item.price,
      note: item.note,
      category: item.category,
      isBought: item.isBought,
      isRecurring: item.isRecurring,
      createdAt: item.createdAt,
    );
  }

  /// Convierte este [ShoppingItemModel] a un Map para Firebase.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      if (price != null) 'price': price,
      'note': note,
      'category': category,
      'isBought': isBought,
      'isRecurring': isRecurring,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
