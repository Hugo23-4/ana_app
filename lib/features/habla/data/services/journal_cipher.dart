import '../../../../core/services/secure_vault_service.dart';
import '../../domain/entities/journal_entry.dart';

/// Cifra y descifra los campos de texto libre del Diario Emocional.
/// El ánimo y la fecha quedan en claro.
class JournalCipher {
  final SecureVaultService vault;

  JournalCipher([SecureVaultService? vault]) : vault = vault ?? SecureVaultService();

  /// Sin PIN configurado la entrada se guarda en claro. Con PIN y bóveda
  /// bloqueada lanza [VaultLockedException] para no escribir texto plano.
  Future<JournalEntry> seal(JournalEntry entry) async {
    if (entry.isLocked) throw const VaultLockedException();
    if (!vault.hasPinSet) return entry;

    return entry.copyWith(
      felt: await _seal(entry.felt),
      affected: await _seal(entry.affected),
      understood: await _seal(entry.understood),
      nextSteps: await _seal(entry.nextSteps),
    );
  }

  /// Marca [JournalEntry.isLocked] si algún campo no se pudo leer, para que no
  /// se pueda sobrescribir el original con un placeholder.
  Future<JournalEntry> open(JournalEntry entry) async {
    final fields = [
      await vault.decrypt(entry.felt),
      await vault.decrypt(entry.affected),
      await vault.decrypt(entry.understood),
      await vault.decrypt(entry.nextSteps),
    ];
    final locked = fields.any(
      (f) => f == SecureVaultService.lockedPlaceholder || f == SecureVaultService.errorPlaceholder,
    );

    return entry.copyWith(
      felt: fields[0],
      affected: fields[1],
      understood: fields[2],
      nextSteps: fields[3],
      isLocked: locked,
    );
  }

  Future<String> _seal(String value) async => value.isEmpty ? value : await vault.encrypt(value);
}
