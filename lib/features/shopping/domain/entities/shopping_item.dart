class ShoppingItem {
  final String id;
  final String name;
  final int quantity;
  final double? price;
  final String note;
  final String category;
  final bool isBought;
  final bool isRecurring;
  final DateTime createdAt;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.price,
    this.note = '',
    this.category = 'Otros',
    this.isBought = false,
    this.isRecurring = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  ShoppingItem copyWith({
    String? id,
    String? name,
    int? quantity,
    double? price,
    String? note,
    String? category,
    bool? isBought,
    bool? isRecurring,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      note: note ?? this.note,
      category: category ?? this.category,
      isBought: isBought ?? this.isBought,
      isRecurring: isRecurring ?? this.isRecurring,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'ShoppingItem(id: $id, name: $name, quantity: $quantity, price: $price, '
           'note: $note, category: $category, isBought: $isBought, '
           'isRecurring: $isRecurring, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShoppingItem &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.price == price &&
        other.note == note &&
        other.category == category &&
        other.isBought == isBought &&
        other.isRecurring == isRecurring &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        quantity.hashCode ^
        (price?.hashCode ?? 0) ^
        note.hashCode ^
        category.hashCode ^
        isBought.hashCode ^
        isRecurring.hashCode ^
        createdAt.hashCode;
  }
}

