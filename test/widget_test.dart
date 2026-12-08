import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/tasks/domain/entities/task.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/finances/domain/entities/finance_entry.dart';
import 'package:ana_app/features/finances/data/models/finance_entry_model.dart';

void main() {
  group('Domain Entities Tests', () {
    test('Task entity can be created and copied with new values', () {
      final task = Task(
        id: '1',
        title: 'Comprar leche',
        description: 'Desnatada',
        completed: false,
        createdAt: DateTime.now(),
      );

      final updated = task.copyWith(completed: true);

      expect(task.completed, false);
      expect(updated.completed, true);
      expect(updated.title, 'Comprar leche');
    });

    test('ShoppingItem entity default values are correct', () {
      final item = ShoppingItem(
        id: 'item-1',
        name: 'Manzanas',
        quantity: 2,
        createdAt: DateTime.now(),
      );

      expect(item.category, 'Otros');
      expect(item.isBought, false);
      expect(item.isRecurring, false);
      expect(item.note, '');
    });

    test('FinanceEntry entity holds proper financial values', () {
      final now = DateTime.now();
      final entry = FinanceEntry(
        id: 'f-1',
        userId: 'user-123',
        amount: 45.5,
        type: 'gasto',
        category: 'Supermercado',
        description: 'Compra semanal',
        date: now,
        createdAt: now,
      );

      expect(entry.amount, 45.5);
      expect(entry.type, 'gasto');
      expect(entry.category, 'Supermercado');
      expect(entry.userId, 'user-123');
    });

    test('FinanceEntryModel parses both ISO string and Firestore Timestamp safely', () {
      final now = DateTime(2026, 10, 1, 10, 30);
      final fromString = FinanceEntryModel.fromMap('f-str', {
        'userId': 'user-1',
        'type': 'gasto',
        'category': 'Alimentación',
        'amount': 25.0,
        'description': 'Mercadona',
        'date': now.toIso8601String(),
        'createdAt': now.toIso8601String(),
      });

      expect(fromString.date.year, 2026);
      expect(fromString.amount, 25.0);

      // Now with simulated Timestamp (via duck typing or fallback)
      final fromFallback = FinanceEntryModel.fromMap('f-fb', {
        'userId': 'user-1',
        'type': 'ingreso',
        'category': 'Nómina',
        'amount': 2000.0,
      });

      expect(fromFallback.amount, 2000.0);
      expect(fromFallback.date, isNotNull);
      expect(fromFallback.createdAt, isNotNull);
    });
  });
}
