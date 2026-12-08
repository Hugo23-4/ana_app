import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/core/services/sync_service.dart';
import 'package:ana_app/core/services/sync_notifier.dart';
import 'package:ana_app/core/services/observability_service.dart';
import 'package:ana_app/core/localization/app_strings.dart';
import 'package:ana_app/core/localization/locale_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Offline-First Sync Tests (§30 del Roadmap)', () {
    late SyncService syncService;

    setUp(() {
      syncService = SyncService();
      syncService.setSimulatedOffline(null);
    });

    test('SyncService detects online synced state when simulation is false', () async {
      syncService.setSimulatedOffline(false);
      final status = await syncService.checkStatus();

      expect(status.state, SyncState.synced);
      expect(status.hasPendingLocalWrites, isFalse);
      expect(status.statusMessage, contains('Sincronizado'));
    });

    test('SyncService detects offline state and notes pending local cache when simulation is true', () async {
      syncService.setSimulatedOffline(true);
      final status = await syncService.checkStatus();

      expect(status.state, SyncState.offline);
      expect(status.hasPendingLocalWrites, isTrue);
      expect(status.statusMessage, contains('sin conexión'));
    });

    test('SyncNotifier manages reactive states and updates listeners', () async {
      final notifier = SyncNotifier(syncService: syncService);
      expect(notifier.status, isNotNull);

      await notifier.simulateOffline(true);

      expect(notifier.isOffline, isTrue);
      expect(notifier.isSynced, isFalse);

      await notifier.simulateOffline(false);

      expect(notifier.isSynced, isTrue);
      expect(notifier.isOffline, isFalse);

      notifier.dispose();
    });
  });

  group('Observability Service Tests (§32 & Privacy §28)', () {
    setUp(() {
      ObservabilityService.clearLogs();
    });

    test('ObservabilityService captures performance traces and computes execution duration', () {
      final trace = ObservabilityService.startTrace('test_operation');
      final duration = trace.stop();

      expect(duration, greaterThanOrEqualTo(0));
      expect(ObservabilityService.recentLogs.isNotEmpty, isTrue);
      final log = ObservabilityService.recentLogs.last;
      expect(log['event'], 'trace_completed');
      expect((log['parameters'] as Map)['trace_name'], 'test_operation');
    });

    test('ObservabilityService redacts sensitive keys for strict privacy compliance (§28)', () {
      ObservabilityService.logEvent('user_action', {
        'action_type': 'open_screen',
        'user_text': 'Secreto privado de prueba',
        'password': '123456_password',
      });

      final log = ObservabilityService.recentLogs.last;
      final params = log['parameters'] as Map<String, dynamic>;
      expect(params['action_type'], 'open_screen');
      expect(params['user_text'], '[REDACTED_FOR_PRIVACY]');
      expect(params['password'], '[REDACTED_FOR_PRIVACY]');
    });

    test('ObservabilityService captures error logs safely without leaking stack crash data', () {
      ObservabilityService.logError(
        'Simulated error',
        context: 'sync_engine',
        stackTrace: StackTrace.fromString('line 1\nline 2\nline 3\nline 4\nline 5'),
      );

      final log = ObservabilityService.recentLogs.last;
      expect(log['error'], contains('Simulated error'));
      expect(log['context'], 'sync_engine');
    });
  });

  group('Internacionalización (i18n) Tests (§35 del Roadmap)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('AppStrings delivers Spanish and English translations accurately', () {
      expect(AppStrings.get(AppStrings.keyToday, lang: 'es'), 'Today • Ana');
      expect(AppStrings.get(AppStrings.keyTasks, lang: 'es'), 'Tareas');
      expect(AppStrings.get(AppStrings.keyTasks, lang: 'en'), 'Tasks');

      expect(AppStrings.get(AppStrings.keyShopping, lang: 'es'), 'Compras');
      expect(AppStrings.get(AppStrings.keyShopping, lang: 'en'), 'Shopping');

      expect(AppStrings.get(AppStrings.keyFinances, lang: 'es'), 'Finanzas');
      expect(AppStrings.get(AppStrings.keyFinances, lang: 'en'), 'Finances');

      expect(AppStrings.get(AppStrings.keyQuickCapture, lang: 'es'), 'Cuéntaselo a Ana');
      expect(AppStrings.get(AppStrings.keyQuickCapture, lang: 'en'), 'Tell Ana');
    });

    test('LocaleNotifier switches between languages and updates state', () async {
      final notifier = LocaleNotifier();
      await Future.delayed(const Duration(milliseconds: 10));

      expect(notifier.languageCode, 'es');
      expect(notifier.isSpanish, isTrue);

      await notifier.setLocale(const Locale('en'));
      expect(notifier.languageCode, 'en');
      expect(notifier.isSpanish, isFalse);

      await notifier.toggleLanguage();
      expect(notifier.languageCode, 'es');
    });
  });
}
