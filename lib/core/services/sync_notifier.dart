import 'dart:async';
import 'package:flutter/foundation.dart';
import 'sync_service.dart';

class SyncNotifier extends ChangeNotifier {
  final SyncService _syncService;
  Timer? _periodicCheckTimer;
  bool _disposed = false;

  SyncStatus _status = SyncStatus(
    state: SyncState.synced,
    lastSyncTime: DateTime.now(),
    statusMessage: 'Sincronizado con la nube',
  );

  SyncNotifier({SyncService? syncService, bool autoStart = true})
      : _syncService = syncService ?? SyncService() {
    if (autoStart) {
      _init();
    }
  }

  SyncStatus get status => _status;
  SyncState get state => _status.state;
  bool get isOffline => _status.state == SyncState.offline;
  bool get isSyncing => _status.state == SyncState.syncing;
  bool get isSynced => _status.state == SyncState.synced;

  void _init() {
    checkSyncStatus();
    _periodicCheckTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!_disposed) {
        checkSyncStatus();
      }
    });
  }

  Future<void> checkSyncStatus() async {
    if (_disposed) return;
    _status = _status.copyWith(state: SyncState.syncing, statusMessage: 'Comprobando sincronización...');
    if (!_disposed) notifyListeners();

    try {
      final newStatus = await _syncService.checkStatus();
      if (!_disposed) {
        _status = newStatus;
        notifyListeners();
      }
    } catch (e) {
      if (!_disposed) {
        _status = SyncStatus(
          state: SyncState.error,
          lastSyncTime: _status.lastSyncTime,
          statusMessage: 'Error de conexión',
          hasPendingLocalWrites: true,
        );
        notifyListeners();
      }
    }
  }

  Future<void> simulateOffline(bool? offline) async {
    _syncService.setSimulatedOffline(offline);
    await checkSyncStatus();
  }

  @override
  void dispose() {
    _disposed = true;
    _periodicCheckTimer?.cancel();
    super.dispose();
  }
}
