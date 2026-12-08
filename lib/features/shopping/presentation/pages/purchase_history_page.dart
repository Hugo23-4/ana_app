import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/shopping_item.dart';
import '../../data/repositories/shopping_repository_impl.dart';

class PurchaseHistoryPage extends StatefulWidget {
  const PurchaseHistoryPage({super.key});

  @override
  State<PurchaseHistoryPage> createState() => _PurchaseHistoryPageState();
}

class _PurchaseHistoryPageState extends State<PurchaseHistoryPage> {
  final ShoppingRepositoryImpl _repo = ShoppingRepositoryImpl();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🧾 Historial de compras"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/estadisticas-compras');
        },
        icon: const Icon(Icons.bar_chart),
        label: const Text('Ver estadísticas'),
      ),
      body: StreamBuilder<List<ShoppingItem>>(
        stream: _repo.getPurchasedItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text("No hay compras registradas"));
          }

          // Agrupar por mes/año
          final Map<String, List<ShoppingItem>> grouped = {};

          for (var item in items) {
            final key = DateFormat('MMMM yyyy', 'es_ES').format(item.createdAt);
            grouped.putIfAbsent(key, () => []).add(item);
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: grouped.entries.map((entry) {
              final mes = entry.key;
              final productos = entry.value;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ExpansionTile(
                  initiallyExpanded: true,
                  title: Text(
                    mes,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${productos.length} productos comprados'),
                  children: productos.map((item) {
                    return ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: Text(item.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.price != null && item.price! > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                '${item.price!.toStringAsFixed(2)} €',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                ),
                              ),
                            ),
                          if (item.isRecurring)
                            const Icon(Icons.repeat, color: Colors.indigo),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
