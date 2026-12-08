import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/shopping_item.dart';
import '../../../finances/domain/entities/finance_entry.dart';
import '../../../finances/presentation/notifiers/finances_notifier.dart';

/// Servicio de integración inteligente entre Shopping y Finanzas (§15 del Roadmap).
///
/// Detecta precios estimados en artículos de la compra y propone registrar el
/// gasto en el módulo de Finanzas con la categoría adecuada, siempre solicitando
/// consentimiento explícito al usuario.
class ShoppingFinanceBridgeService {
  /// Extrae el precio estimado de un [ShoppingItem].
  ///
  /// Primero comprueba el campo `price`. Si no está definido, inspecciona el
  /// nombre o la nota del artículo buscando patrones numéricos y de moneda (ej. "249 €", "12.50 eur", "— 249").
  static double? extractPrice(ShoppingItem item) {
    if (item.price != null && item.price! > 0) {
      return item.price;
    }

    final combined = '${item.name} ${item.note}'.trim();
    if (combined.isEmpty) return null;

    // Patrón 1: 249 € o 249 eur o 249 euros
    final matchSuffix = RegExp(
      r'([0-9]+(?:[.,][0-9]{1,2})?)\s*(?:€|eur|euros|\$)',
      caseSensitive: false,
    ).firstMatch(combined);

    if (matchSuffix != null) {
      final raw = matchSuffix.group(1)!.replaceAll(',', '.');
      return double.tryParse(raw);
    }

    // Patrón 2: € 249 o eur 249
    final matchPrefix = RegExp(
      r'(?:€|eur|euros|\$)\s*([0-9]+(?:[.,][0-9]{1,2})?)',
      caseSensitive: false,
    ).firstMatch(combined);

    if (matchPrefix != null) {
      final raw = matchPrefix.group(1)!.replaceAll(',', '.');
      return double.tryParse(raw);
    }

    // Patrón 3: Separador con guión: "Monitor — 249" o "Monitor - 249"
    final matchDash = RegExp(
      r'[-—]\s*([0-9]+(?:[.,][0-9]{1,2})?)(?:\s*(?:€)?)',
      caseSensitive: false,
    ).firstMatch(combined);

    if (matchDash != null) {
      final raw = matchDash.group(1)!.replaceAll(',', '.');
      return double.tryParse(raw);
    }

    return null;
  }

  /// Mapea la categoría de Shopping a la categoría correspondiente en Finanzas.
  /// Ejemplo roadmap: Tecnología -> Electrónica.
  static String mapCategoryToFinance(String shoppingCategory) {
    final lower = shoppingCategory.toLowerCase().trim();
    if (lower.contains('tecnolog') || lower.contains('electr') || lower.contains('gadget')) {
      return 'Electrónica';
    }
    if (lower.contains('aliment') || lower.contains('comida') || lower.contains('super')) {
      return 'Comida';
    }
    if (lower.contains('hogar') || lower.contains('casa')) {
      return 'Hogar';
    }
    if (lower.contains('person') || lower.contains('salud') || lower.contains('farmacia')) {
      return 'Salud';
    }
    if (lower.contains('ocio') || lower.contains('entretenimiento')) {
      return 'Ocio';
    }
    return 'Otros';
  }

  /// Muestra una propuesta modal interactiva al usuario para registrar el gasto en Finanzas.
  /// Retorna `true` si el gasto fue registrado, `false` si el usuario decidió no registrarlo,
  /// o `null` si cerró el diálogo sin decidir.
  static Future<bool?> promptExpenseProposal({
    required BuildContext context,
    required ShoppingItem item,
    required double price,
  }) async {
    final financeCategory = mapCategoryToFinance(item.category);
    final theme = Theme.of(context);

    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance_wallet, color: Colors.teal, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sugerencia de Ana (Finanzas)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Conectar compra realizada con Finanzas',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Concepto:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Categoría propuesta:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Chip(
                          label: Text(financeCategory, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          backgroundColor: Colors.teal.withValues(alpha: 0.1),
                          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Importe del gasto:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text(
                          '${price.toStringAsFixed(2)} €',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Solo comprar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Registrar gasto'),
                      onPressed: () {
                        final financesNotifier = context.read<FinancesNotifier>();
                        final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
                        Navigator.pop(ctx, true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gasto de ${price.toStringAsFixed(2)} € registrado en Finanzas ✓'),
                            backgroundColor: Colors.teal,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        financesNotifier.addEntry(FinanceEntry(
                          id: '',
                          userId: uid,
                          type: 'gasto',
                          category: financeCategory,
                          amount: price,
                          description: 'Compra: ${item.name}',
                          date: DateTime.now(),
                          createdAt: DateTime.now(),
                        ));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
