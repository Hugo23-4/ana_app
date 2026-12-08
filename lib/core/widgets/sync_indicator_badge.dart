import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sync_notifier.dart';
import '../services/sync_service.dart';

/// Indicador visual del estado de sincronización y offline-first (§30 & §32 del Roadmap)
class SyncIndicatorBadge extends StatelessWidget {
  final bool showLabel;

  const SyncIndicatorBadge({super.key, this.showLabel = false});

  void _showSyncDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Consumer<SyncNotifier>(
          builder: (context, syncNotifier, _) {
            final isOffline = syncNotifier.isOffline;
            final isSyncing = syncNotifier.isSyncing;
            final lastSync = syncNotifier.status.lastSyncTime;
            final timeStr = "${lastSync.hour.toString().padLeft(2, '0')}:${lastSync.minute.toString().padLeft(2, '0')}";

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isOffline
                              ? Colors.amber.shade100
                              : isSyncing
                                  ? Colors.blue.shade100
                                  : Colors.teal.shade100,
                          child: Icon(
                            isOffline
                                ? Icons.cloud_off_rounded
                                : isSyncing
                                    ? Icons.sync_rounded
                                    : Icons.cloud_done_rounded,
                            color: isOffline
                                ? Colors.amber.shade900
                                : isSyncing
                                    ? Colors.blue.shade900
                                    : Colors.teal.shade900,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOffline
                                    ? 'Modo sin conexión'
                                    : isSyncing
                                        ? 'Sincronizando...'
                                        : 'Sincronizado con la nube',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                'Última comprobación: $timeStr',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        'Arquitectura Offline-First (§30):\n'
                        'Ana funciona sin interrupciones incluso sin conexión a Internet. '
                        'Todas tus tareas, notas, finanzas y compras se guardan localmente al instante '
                        'y se sincronizan automáticamente con Firebase al recuperar la conexión.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: isSyncing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.refresh_rounded),
                      label: const Text('Comprobar sincronización ahora'),
                      onPressed: isSyncing
                          ? null
                          : () {
                              syncNotifier.checkSyncStatus();
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncNotifier>(
      builder: (context, syncNotifier, _) {
        final status = syncNotifier.status;
        final isOffline = status.state == SyncState.offline;
        final isSyncing = status.state == SyncState.syncing;

        final Color color = isOffline
            ? Colors.amber.shade700
            : isSyncing
                ? Colors.blue.shade600
                : Colors.teal.shade600;

        final IconData icon = isOffline
            ? Icons.cloud_off_rounded
            : isSyncing
                ? Icons.sync_rounded
                : Icons.cloud_done_rounded;

        if (showLabel) {
          return InkWell(
            onTap: () => _showSyncDetails(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 6),
                  Text(
                    isOffline ? 'Offline' : (isSyncing ? 'Sincronizando' : 'Sincronizado'),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
            ),
          );
        }

        return IconButton(
          icon: Icon(icon, color: color, size: 20),
          tooltip: status.statusMessage,
          onPressed: () => _showSyncDetails(context),
        );
      },
    );
  }
}
