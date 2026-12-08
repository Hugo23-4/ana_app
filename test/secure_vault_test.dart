import 'package:ana_app/core/services/secure_vault_service.dart';
import 'package:ana_app/features/habla/data/services/journal_cipher.dart';
import 'package:ana_app/features/habla/domain/entities/journal_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final vault = SecureVaultService();
  final entry = JournalEntry(
    id: '1',
    userId: 'u',
    date: DateTime(2026, 12, 8),
    felt: 'Me sentí vulnerable en la reunión',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    SecureVaultService.iterations = 10;
    await vault.reset();
  });

  group('SecureVaultService', () {
    test('rejects short PINs', () {
      expect(vault.setupMasterPin('12345'), throwsArgumentError);
    });

    test('unlock accepts only the configured PIN', () async {
      await vault.setupMasterPin('123456');
      vault.lock();

      expect(await vault.unlock('000000'), isFalse);
      expect(vault.isUnlocked, isFalse);
      expect(await vault.unlock('123456'), isTrue);
      expect(vault.isUnlocked, isTrue);
    });

    test('PIN survives an app restart', () async {
      await vault.setupMasterPin('123456');
      vault.lock();
      await vault.load();

      expect(vault.hasPinSet, isTrue);
      expect(await vault.unlock('654321'), isFalse);
    });

    test('round trips and never repeats ciphertext', () async {
      await vault.setupMasterPin('123456');
      const secret = 'IBAN ES91 2100 0418 — 12.000€';

      final a = await vault.encrypt(secret);
      final b = await vault.encrypt(secret);

      expect(a, isNot(contains('ES91')));
      expect(a, isNot(equals(b)));
      expect(await vault.decrypt(a), secret);
    });

    test('same PIN after reinstall still reads old records', () async {
      await vault.setupMasterPin('123456');
      final old = await vault.encrypt('antiguo');
      await vault.reset();
      await vault.setupMasterPin('123456');

      expect(await vault.decrypt(old), 'antiguo');
    });

    test('another PIN or tampered data cannot be read', () async {
      await vault.setupMasterPin('123456');
      final cipher = await vault.encrypt('secreto');

      expect(await vault.decrypt('${cipher}AAAA'), SecureVaultService.errorPlaceholder);

      await vault.reset();
      await vault.setupMasterPin('999999');
      expect(await vault.decrypt(cipher), SecureVaultService.errorPlaceholder);
    });

    test('locked vault hides content and refuses to encrypt', () async {
      await vault.setupMasterPin('123456');
      final cipher = await vault.encrypt('secreto');
      vault.lock();

      expect(await vault.decrypt(cipher), SecureVaultService.lockedPlaceholder);
      expect(() => vault.encrypt('x'), throwsA(isA<VaultLockedException>()));
    });
  });

  group('JournalCipher', () {
    final journal = JournalCipher(vault);

    test('keeps entries in clear when there is no PIN', () async {
      expect((await journal.seal(entry)).felt, entry.felt);
    });

    test('encrypts text fields and restores them', () async {
      await vault.setupMasterPin('123456');
      final sealed = await journal.seal(entry);

      expect(vault.isEncrypted(sealed.felt), isTrue);
      expect(sealed.affected, isEmpty);

      final opened = await journal.open(sealed);
      expect(opened.felt, entry.felt);
      expect(opened.isLocked, isFalse);
    });

    test('never writes plaintext or placeholders while locked', () async {
      await vault.setupMasterPin('123456');
      final sealed = await journal.seal(entry);
      vault.lock();

      expect(journal.seal(entry), throwsA(isA<VaultLockedException>()));

      final opened = await journal.open(sealed);
      expect(opened.isLocked, isTrue);

      await vault.unlock('123456');
      expect(journal.seal(opened), throwsA(isA<VaultLockedException>()));
    });
  });
}
