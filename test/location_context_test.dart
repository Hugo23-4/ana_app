import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/core/services/location_context_service.dart';

void main() {
  group('LocationContextService Tests (§6 & §22 Geofencing & Location Context)', () {
    late LocationContextService service;

    setUp(() {
      service = LocationContextService();
      service.setZone(UserLocationZone.home);
    });

    test('initial zone is home and updates reactively', () {
      expect(service.currentZone, equals(UserLocationZone.home));
      expect(service.getZoneName(UserLocationZone.home), contains('casa'));

      bool notified = false;
      service.addListener(() => notified = true);

      service.setZone(UserLocationZone.supermarket);
      expect(service.currentZone, equals(UserLocationZone.supermarket));
      expect(notified, isTrue);
    });

    test('generates proactive supermarket shopping suggestion when pending items > 0', () {
      service.setZone(UserLocationZone.supermarket);

      final suggestions = service.getSuggestions(
        pendingShoppingCount: 5,
        pendingWorkTasksCount: 0,
        todayRemindersCount: 0,
      );

      expect(suggestions.length, equals(1));
      expect(suggestions.first.zone, equals(UserLocationZone.supermarket));
      expect(suggestions.first.targetRoute, equals('/compras'));
      expect(suggestions.first.badgeCount, equals(5));
      expect(suggestions.first.description, contains('5 artículos'));
    });

    test('does not generate shopping suggestion if pending items == 0', () {
      service.setZone(UserLocationZone.supermarket);

      final suggestions = service.getSuggestions(
        pendingShoppingCount: 0,
        pendingWorkTasksCount: 2,
        todayRemindersCount: 1,
      );

      expect(suggestions.isEmpty, isTrue);
    });

    test('generates work focus suggestion when in office with pending tasks', () {
      service.setZone(UserLocationZone.work);

      final suggestions = service.getSuggestions(
        pendingShoppingCount: 2,
        pendingWorkTasksCount: 4,
        todayRemindersCount: 0,
      );

      expect(suggestions.length, equals(1));
      expect(suggestions.first.zone, equals(UserLocationZone.work));
      expect(suggestions.first.targetRoute, equals('/tareas'));
      expect(suggestions.first.badgeCount, equals(4));
    });

    test('generates gym focus suggestion in gym zone', () {
      service.setZone(UserLocationZone.gym);

      final suggestions = service.getSuggestions(
        pendingShoppingCount: 0,
        pendingWorkTasksCount: 0,
        todayRemindersCount: 0,
      );

      expect(suggestions.length, equals(1));
      expect(suggestions.first.targetRoute, equals('/focus'));
    });
  });
}
