import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/finance_entry.dart';

class FinanceEntryModel extends FinanceEntry {
  const FinanceEntryModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.category,
    required super.amount,
    required super.description,
    required super.date,
    super.isRecurring = false,
    super.recurrence,
    required super.createdAt,
  });

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'category': category,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'isRecurring': isRecurring,
      'recurrence': recurrence,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FinanceEntryModel.fromMap(String id, Map<String, dynamic> map) {
    return FinanceEntryModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'gasto',
      category: map['category'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      date: _parseDate(map['date']),
      isRecurring: map['isRecurring'] ?? false,
      recurrence: map['recurrence'],
      createdAt: _parseDate(map['createdAt']),
    );
  }

  factory FinanceEntryModel.fromEntity(FinanceEntry entry) {
    return FinanceEntryModel(
      id: entry.id,
      userId: entry.userId,
      type: entry.type,
      category: entry.category,
      amount: entry.amount,
      description: entry.description,
      date: entry.date,
      isRecurring: entry.isRecurring,
      recurrence: entry.recurrence,
      createdAt: entry.createdAt,
    );
  }
}
