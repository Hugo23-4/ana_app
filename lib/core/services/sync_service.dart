import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum SyncState {
  synced,
  syncing,
  offline,
  error,
}

class SyncStatus {
  final SyncState state;
  final DateTime lastSyncTime;
  final String statusMessage;
  final bool hasPendingLocalWrites;

  const SyncStatus({
    required this.state,
    required this.lastSyncTime,
    required this.statusMessage,
    this.hasPendingLocalWrites = false,
  });

  SyncStatus copyWith({
    SyncState? state,
    DateTime? lastSyncTime,
    String? statusMessage,
    bool? hasPendingLocalWrites,
  }) {
    return SyncStatus(
      state: state ?? this.state,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      statusMessage: statusMessage ?? this.statusMessage,
      hasPendingLocalWrites: hasPendingLocalWrites ?? this.hasPendingLocalWrites,
    );
  }
}

/// Servicio Offline-First de Sincronización (§30 del Roadmap)
/// Gestiona la caché local de Firestore y la visibilidad del estado de red
class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  bool? _simulatedOffline;
  DateTime _lastSync = DateTime.now();

  /// Habilita explícitamente el almacenamiento local ilimitado en Firestore
  void configurePersistence([FirebaseFirestore? firestore]) {
    try {
      final db = firestore ?? FirebaseFirestore.instance;
      db.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      // Ignorar si Firestore ya ha sido inicializado en ejecución o en tests
      debugPrint('[SyncService] Nota sobre configuración de persistencia: $e');
    }
  }

  /// Permite simular estado offline para tests o modo avión manual
  void setSimulatedOffline(bool? offline) {
    _simulatedOffline = offline;
  }

  /// Comprueba el estado de sincronización y conectividad
  Future<SyncStatus> checkStatus() async {
    if (_simulatedOffline == true) {
      return SyncStatus(
        state: SyncState.offline,
        lastSyncTime: _lastSync,
        statusMessage: 'Modo sin conexión • Cambios guardados localmente',
        hasPendingLocalWrites: true,
      );
    }

    if (_simulatedOffline == false || kIsWeb) {
      _lastSync = DateTime.now();
      return SyncStatus(
        state: SyncState.synced,
        lastSyncTime: _lastSync,
        statusMessage: 'Sincronizado con la nube',
        hasPendingLocalWrites: false,
      );
    }

    // Comprobación de conectividad real mediante lookup DNS ligero
    try {
      final result = await InternetAddress.lookup('firebase.google.com')
          .timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        _lastSync = DateTime.now();
        return SyncStatus(
          state: SyncState.synced,
          lastSyncTime: _lastSync,
          statusMessage: 'Sincronizado con la nube',
          hasPendingLocalWrites: false,
        );
      } else {
        return SyncStatus(
          state: SyncState.offline,
          lastSyncTime: _lastSync,
          statusMessage: 'Modo sin conexión • Cambios guardados localmente',
          hasPendingLocalWrites: true,
        );
      }
    } catch (_) {
      return SyncStatus(
        state: SyncState.offline,
        lastSyncTime: _lastSync,
        statusMessage: 'Modo sin conexión • Cambios guardados localmente',
        hasPendingLocalWrites: true,
      );
    }
  }
}
