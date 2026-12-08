import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/location_context_service.dart';
import '../../../shopping/presentation/notifiers/shopping_notifier.dart';
import '../../../tasks/presentation/notifiers/task_notifier.dart';
import '../../../reminders/presentation/notifiers/reminders_notifier.dart';

/// Widget de Banner de Contexto de Ubicación y Geofencing Proactivo (§6, §22 del Roadmap).
class LocationContextBanner extends StatelessWidget {
  const LocationContextBanner({super.key});

  void _showZoneSelector(BuildContext context, LocationContextService service) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '📍 Ubicación Contextual (§6 & §22)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Text(
                  'Ana adapta sugerencias y recordatorios según el lugar donde te encuentres.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                _buildZoneTile(ctx, service, UserLocationZone.home, '🏠 En casa', 'Recordatorios domésticos, descanso y check-in'),
                _buildZoneTile(ctx, service, UserLocationZone.work, '💼 En la oficina / Trabajo', 'Foco profesional, modo Focus y tareas clave'),
                _buildZoneTile(ctx, service, UserLocationZone.supermarket, '🛒 En el supermercado', 'Lista de compras proactiva y marcas rápidas'),
                _buildZoneTile(ctx, service, UserLocationZone.gym, '💪 En el gimnasio', 'Sesiones Focus y entrenamiento de energía'),
                _buildZoneTile(ctx, service, UserLocationZone.transit, '🚗 En tránsito / De camino', 'Rutas, eventos y avisos de agenda'),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildZoneTile(
    BuildContext context,
    LocationContextService service,
    UserLocationZone zone,
    String title,
    String subtitle,
  ) {
    final isSelected = service.currentZone == zone;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: isSelected
          ? (isDark ? Colors.indigo.shade900.withValues(alpha: 0.4) : Colors.indigo.shade50)
          : null,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? Colors.indigo : null,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.indigo, size: 20) : null,
      onTap: () {
        service.setZone(zone);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationService = LocationContextService();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: locationService,
      builder: (context, _) {
        final shoppingNotifier = context.watch<ShoppingNotifier>();
        final taskNotifier = context.watch<TaskNotifier>();
        final remindersNotifier = context.watch<RemindersNotifier>();

        final pendingShopping = shoppingNotifier.pendingItems.length;
        final pendingTasks = taskNotifier.tasks.where((t) => !t.completed).length;
        final pendingReminders = remindersNotifier.reminders.length;

        final suggestions = locationService.getSuggestions(
          pendingShoppingCount: pendingShopping,
          pendingWorkTasksCount: pendingTasks,
          todayRemindersCount: pendingReminders,
        );

        final currentZoneName = locationService.getZoneName(locationService.currentZone);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barra de estado de ubicación y chip interactivo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => _showZoneSelector(context, locationService),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF222430) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.indigo.withValues(alpha: isDark ? 0.3 : 0.15),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.indigo),
                        const SizedBox(width: 4),
                        Text(
                          currentZoneName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.expand_more, size: 14, color: Colors.grey.shade500),
                      ],
                    ),
                  ),
                ),
                if (suggestions.isNotEmpty)
                  Text(
                    '${suggestions.length} sugerencia contextual',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.indigo.shade200 : Colors.indigo.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),

            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...suggestions.map((sug) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                          : [Colors.indigo.shade50, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.indigo.withValues(alpha: isDark ? 0.4 : 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sug.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  sug.description,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => Navigator.pushNamed(context, sug.targetRoute),
                            child: Text(sug.actionLabel),
                          ),
                        ],
                      ),

                      // Vista previa interactiva de compras si estás en el supermercado
                      if (sug.zone == UserLocationZone.supermarket && shoppingNotifier.pendingItems.isNotEmpty) ...[
                        const Divider(height: 16),
                        const Text(
                          'Artículos pendientes de comprar:',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        ...shoppingNotifier.pendingItems.take(3).map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: item.isBought,
                                    activeColor: Colors.teal,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                    onChanged: (_) {
                                      shoppingNotifier.toggleItemBought(item.id);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ],
        );
      },
    );
  }
}
