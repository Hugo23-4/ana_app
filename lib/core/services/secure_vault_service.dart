import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown when protected data would be written while the vault is locked.
class VaultLockedException implements Exception {
  const VaultLockedException();

  @override
  String toString() => 'La bóveda está bloqueada. Desbloquéala para guardar datos protegidos.';
}

/// Bóveda cifrada (§13, §28, §29): AES-256-GCM con clave derivada del PIN
/// mediante PBKDF2-HMAC-SHA256. El PIN nunca se guarda; en disco solo quedan
/// la sal y un verificador cifrado.
///
/// Formato de payload: `ENC2::<salt b64>:<nonce+cipher+mac b64>`. La sal viaja
/// con cada registro, así que se puede descifrar tras reinstalar con el mismo PIN.
class SecureVaultService extends ChangeNotifier {
  static final SecureVaultService _instance = SecureVaultService._internal();
  factory SecureVaultService() => _instance;
  SecureVaultService._internal();

  static const prefix = 'ENC2::';
  static const minPinLength = 6;
  static const lockedPlaceholder = '[🔒 Contenido cifrado: desbloquea la Bóveda]';
  static const errorPlaceholder = '[⚠️ No se puede descifrar con este PIN]';
  static const _saltKey = 'vault_salt';
  static const _verifierKey = 'vault_verifier';
  static const _verifierText = 'ana_vault';

  @visibleForTesting
  static int iterations = 100000;

  final _cipher = AesGcm.with256bits();
  final Map<String, SecretKey> _keys = {};
  String? _salt;
  String? _verifier;
  String? _sessionPin;

  bool get isUnlocked => _sessionPin != null;
  bool get hasPinSet => _verifier != null;

  /// Lee la configuración persistida. Llamar al arrancar la app.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _salt = prefs.getString(_saltKey);
    _verifier = prefs.getString(_verifierKey);
    notifyListeners();
  }

  Future<void> setupMasterPin(String pin) async {
    if (pin.length < minPinLength) {
      throw ArgumentError('El PIN debe tener al menos $minPinLength caracteres');
    }
    final random = Random.secure();
    final salt = base64Encode(List<int>.generate(16, (_) => random.nextInt(256)));
    _keys.clear();
    final verifier = await _seal(_verifierText, pin, salt);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_verifierKey, verifier);
    _salt = salt;
    _verifier = verifier;
    _sessionPin = pin;
    notifyListeners();
  }

  /// Desbloquea comprobando el PIN. Sin PIN previo, lo configura.
  Future<bool> unlock(String pin) async {
    if (!hasPinSet) {
      await setupMasterPin(pin);
      return true;
    }
    _keys.clear();
    if (await _open(_verifier!, pin) != _verifierText) return false;
    _sessionPin = pin;
    notifyListeners();
    return true;
  }

  /// Bloquea y borra PIN y claves de memoria.
  void lock() {
    _sessionPin = null;
    _keys.clear();
    notifyListeners();
  }

  Future<String> encrypt(String plainText) {
    final pin = _sessionPin;
    final salt = _salt;
    if (pin == null || salt == null) throw const VaultLockedException();
    return _seal(plainText, pin, salt);
  }

  /// Devuelve el texto en claro, el propio texto si no estaba cifrado, o un
  /// placeholder si no se puede leer.
  Future<String> decrypt(String text) async {
    if (!isEncrypted(text)) return text;
    final pin = _sessionPin;
    if (pin == null) return lockedPlaceholder;
    return await _open(text, pin) ?? errorPlaceholder;
  }

  bool isEncrypted(String text) => text.startsWith(prefix);

  /// Borra la configuración (tests).
  @visibleForTesting
  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saltKey);
    await prefs.remove(_verifierKey);
    _salt = null;
    _verifier = null;
    lock();
  }

  Future<SecretKey> _key(String pin, String salt) async {
    return _keys[salt] ??= await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    ).deriveKeyFromPassword(password: pin, nonce: base64Decode(salt));
  }

  Future<String> _seal(String plainText, String pin, String salt) async {
    final box = await _cipher.encrypt(
      utf8.encode(plainText),
      secretKey: await _key(pin, salt),
    );
    return '$prefix$salt:${base64Encode(box.concatenation())}';
  }

  Future<String?> _open(String payload, String pin) async {
    try {
      final parts = payload.substring(prefix.length).split(':');
      final box = SecretBox.fromConcatenation(
        base64Decode(parts[1]),
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      final bytes = await _cipher.decrypt(box, secretKey: await _key(pin, parts[0]));
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }
}
