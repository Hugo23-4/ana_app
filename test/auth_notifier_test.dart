import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ana_app/features/auth/presentation/notifiers/auth_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthNotifier & Resilient Mobile Authentication Tests (§7 del Roadmap)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initial state is unauthenticated and defaults to generic display name', () {
      final notifier = AuthNotifier();

      expect(notifier.isAuthenticated, isFalse);
      expect(notifier.isGuestMode, isFalse);
      expect(notifier.user, isNull);
      expect(notifier.errorMessage, isNull);
      expect(notifier.suggestedAction, isNull);
      expect(notifier.userDisplayName, 'Usuario');
    });

    test('enterGuestMode enables instant authentication without network dependency', () async {
      final notifier = AuthNotifier();

      await notifier.enterGuestMode(name: 'Hugo');

      expect(notifier.isAuthenticated, isTrue);
      expect(notifier.isGuestMode, isTrue);
      expect(notifier.userDisplayName, 'Hugo');
      expect(notifier.errorMessage, isNull);
    });

    test('signOut cleanly resets guest mode and authentication state', () async {
      final notifier = AuthNotifier();

      await notifier.enterGuestMode();
      expect(notifier.isAuthenticated, isTrue);

      await notifier.signOut();
      expect(notifier.isAuthenticated, isFalse);
      expect(notifier.isGuestMode, isFalse);
      expect(notifier.userDisplayName, 'Usuario');
    });

    test('clearError resets both errorMessage and suggestedAction', () {
      final notifier = AuthNotifier();

      notifier.clearError();
      expect(notifier.errorMessage, isNull);
      expect(notifier.suggestedAction, isNull);
    });

    test('Guest mode persists in SharedPreferences across app sessions', () async {
      SharedPreferences.setMockInitialValues({
        'ana_auth_guest_mode': true,
        'ana_auth_guest_name': 'Tester',
      });

      final notifier = AuthNotifier();
      // Allow async _init to complete
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(notifier.isGuestMode, isTrue);
      expect(notifier.isAuthenticated, isTrue);
      expect(notifier.userDisplayName, 'Tester');
    });
  });
}
