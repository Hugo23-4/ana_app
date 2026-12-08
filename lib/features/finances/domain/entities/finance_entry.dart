class FinanceEntry {
  final String id;
  final String userId;
  final String type; // "ingreso" o "gasto"
  final String category;
  final double amount;
  final String description;
  final DateTime date;
  final bool isRecurring;
  final String? recurrence;
  final DateTime createdAt;

  const FinanceEntry({
    required this.id,
    required this.userId,
    required this.type,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    this.isRecurring = false,
    this.recurrence,
    required this.createdAt,
  });

  FinanceEntry copyWith({
    String? id,
    String? userId,
    String? type,
    String? category,
    double? amount,
    String? description,
    DateTime? date,
    bool? isRecurring,
    String? recurrence,
    DateTime? createdAt,
  }) {
    return FinanceEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrence: recurrence ?? this.recurrence,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
