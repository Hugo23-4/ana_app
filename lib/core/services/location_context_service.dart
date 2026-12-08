import 'package:flutter/foundation.dart';

/// Tipos de zonas contextuales reconocidas por Ana (§6, §22 del Roadmap).
enum UserLocationZone {
  home,
  work,
  supermarket,
  gym,
  transit,
  unknown,
}

/// Sugerencia contextual proactiva disparada por ubicación.
class LocationSuggestion {
  final String id;
  final UserLocationZone zone;
  final String title;
  final String description;
  final String actionLabel;
  final String targetRoute;
  final int badgeCount;

  const LocationSuggestion({
    required this.id,
    required this.zone,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.targetRoute,
    this.badgeCount = 0,
  });
}

/// Servicio de Contexto de Ubicación y Geofencing Proactivo (§6, §22 del Roadmap).
/// Ofrece sugerencias oportunas en el Dashboard según la zona física actual del usuario.
class LocationContextService extends ChangeNotifier {
  static final LocationContextService _instance = LocationContextService._internal();
  factory LocationContextService() => _instance;
  LocationContextService._internal();

  UserLocationZone _currentZone = UserLocationZone.home;
  UserLocationZone get currentZone => _currentZone;

  /// Cambia la zona actual (manual o detectada) y notifica a los listeners.
  void setZone(UserLocationZone zone) {
    if (_currentZone != zone) {
      _currentZone = zone;
      notifyListeners();
    }
  }

  /// Devuelve el nombre legible en español de la zona.
  String getZoneName(UserLocationZone zone) {
    switch (zone) {
      case UserLocationZone.home:
        return 'En casa';
      case UserLocationZone.work:
        return 'En la oficina';
      case UserLocationZone.supermarket:
        return 'En el supermercado';
      case UserLocationZone.gym:
        return 'En el gimnasio';
      case UserLocationZone.transit:
        return 'En tránsito / De camino';
      case UserLocationZone.unknown:
        return 'Ubicación libre';
    }
  }

  /// Calcula sugerencias proactivas según la zona actual y los elementos pendientes.
  List<LocationSuggestion> getSuggestions({
    required int pendingShoppingCount,
    required int pendingWorkTasksCount,
    required int todayRemindersCount,
  }) {
    final suggestions = <LocationSuggestion>[];

    switch (_currentZone) {
      case UserLocationZone.supermarket:
        if (pendingShoppingCount > 0) {
          suggestions.add(
            LocationSuggestion(
              id: 'loc_supermarket_shopping',
              zone: UserLocationZone.supermarket,
              title: '🛒 Estás en el supermercado',
              description: 'Tienes $pendingShoppingCount artículos pendientes en tu lista de compras.',
              actionLabel: 'Abrir Lista',
              targetRoute: '/compras',
              badgeCount: pendingShoppingCount,
            ),
          );
        }
        break;

      case UserLocationZone.work:
        if (pendingWorkTasksCount > 0) {
          suggestions.add(
            LocationSuggestion(
              id: 'loc_work_focus',
              zone: UserLocationZone.work,
              title: '💼 Modo Trabajo Activo',
              description: 'Tienes $pendingWorkTasksCount tareas profesionales preparadas para hoy.',
              actionLabel: 'Ver Tareas',
              targetRoute: '/tareas',
              badgeCount: pendingWorkTasksCount,
            ),
          );
        }
        break;

      case UserLocationZone.home:
        if (todayRemindersCount > 0) {
          suggestions.add(
            LocationSuggestion(
              id: 'loc_home_reminders',
              zone: UserLocationZone.home,
              title: '🏠 De vuelta en casa',
              description: 'Tienes $todayRemindersCount recordatorios activos para hoy.',
              actionLabel: 'Ver Recordatorios',
              targetRoute: '/recordatorios',
              badgeCount: todayRemindersCount,
            ),
          );
        }
        break;

      case UserLocationZone.gym:
        suggestions.add(
          const LocationSuggestion(
            id: 'loc_gym_focus',
            zone: UserLocationZone.gym,
            title: '💪 Sesión de Entrenamiento',
            description: 'Inicia un bloque de enfoque para registrar tu sesión.',
            actionLabel: 'Abrir Focus',
            targetRoute: '/focus',
          ),
        );
        break;

      case UserLocationZone.transit:
      case UserLocationZone.unknown:
        break;
    }

    return suggestions;
  }
}
