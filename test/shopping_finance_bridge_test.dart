import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/shopping/domain/entities/shopping_item.dart';
import 'package:ana_app/features/shopping/data/models/shopping_item_model.dart';
import 'package:ana_app/features/shopping/domain/services/shopping_finance_bridge_service.dart';

void main() {
  group('ShoppingFinanceBridgeService Tests (Section 15 Finance + Shopping Bridge)', () {
    test('extractPrice returns explicit price if defined in ShoppingItem', () {
      final item = ShoppingItem(
        id: '1',
        name: 'Monitor',
        quantity: 1,
        price: 249.0,
      );

      final price = ShoppingFinanceBridgeService.extractPrice(item);
      expect(price, 249.0);
    });

    test('extractPrice extracts price from name with dash syntax (e.g. "Monitor — 249 €")', () {
      final item = ShoppingItem(
        id: '2',
        name: 'Monitor — 249 €',
        quantity: 1,
      );

      final price = ShoppingFinanceBridgeService.extractPrice(item);
      expect(price, 249.0);
    });

    test('extractPrice extracts price from note with euro suffix (e.g. "cuesta 15,50 €")', () {
      final item = ShoppingItem(
        id: '3',
        name: 'Café de especialidad',
        quantity: 1,
        note: 'Cuesta 15,50 € en la tienda',
      );

      final price = ShoppingFinanceBridgeService.extractPrice(item);
      expect(price, 15.50);
    });

    test('extractPrice extracts price from currency prefix (e.g. "€ 45.99")', () {
      final item = ShoppingItem(
        id: '4',
        name: 'Teclado inalámbrico',
        quantity: 1,
        note: '€ 45.99',
      );

      final price = ShoppingFinanceBridgeService.extractPrice(item);
      expect(price, 45.99);
    });

    test('extractPrice returns null when no price is mentioned', () {
      final item = ShoppingItem(
        id: '5',
        name: 'Manzanas',
        quantity: 6,
        note: 'Comprar de las rojas',
      );

      final price = ShoppingFinanceBridgeService.extractPrice(item);
      expect(price, isNull);
    });

    test('mapCategoryToFinance maps categories correctly according to roadmap', () {
      expect(ShoppingFinanceBridgeService.mapCategoryToFinance('Tecnología'), 'Electrónica');
      expect(ShoppingFinanceBridgeService.mapCategoryToFinance('Alimentación'), 'Comida');
      expect(ShoppingFinanceBridgeService.mapCategoryToFinance('Hogar'), 'Hogar');
      expect(ShoppingFinanceBridgeService.mapCategoryToFinance('Personal'), 'Salud');
      expect(ShoppingFinanceBridgeService.mapCategoryToFinance('Otros'), 'Otros');
    });

    test('ShoppingItem and ShoppingItemModel preserve price across copyWith and serialization', () {
      final item = ShoppingItem(
        id: 'item_1',
        name: 'Auriculares',
        quantity: 1,
        price: 89.95,
        category: 'Tecnología',
      );

      final copy = item.copyWith(price: 79.99);
      expect(copy.price, 79.99);
      expect(copy.name, 'Auriculares');

      final model = ShoppingItemModel.fromEntity(item);
      expect(model.price, 89.95);

      final map = model.toMap();
      expect(map['price'], 89.95);
      expect(map['name'], 'Auriculares');
    });
  });
}
