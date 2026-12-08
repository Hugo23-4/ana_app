import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Notifier de Autenticación para Ana App (§7 del Roadmap)
/// Gestiona la sesión reactiva de Firebase Auth y el modo Invitado/Demo persistente
/// garantizando que nunca se bloquee el acceso por fallos de red, inicialización o configuración.
class AuthNotifier extends ChangeNotifier {
  static const String _keyGuestMode = 'ana_auth_guest_mode';
  static const String _keyGuestName = 'ana_auth_guest_name';

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  bool _isGuestMode = false;
  String _guestName = 'Invitado';
  bool _isLoading = false;
  String? _errorMessage;
  String? _suggestedAction; // e.g. 'register', 'offline'

  AuthNotifier({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? _safeFirebaseAuth(),
        _firestore = firestore ?? _safeFirestore() {
    _init();
  }

  static FirebaseAuth? _safeFirebaseAuth() {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  static FirebaseFirestore? _safeFirestore() {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  // --- Getters ---
  User? get user => _auth?.currentUser;
  String? get userEmail => _auth?.currentUser?.email;
  bool get isGuestMode => _isGuestMode;
  bool get isGuest => _isGuestMode;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get suggestedAction => _suggestedAction;

  /// True si el usuario tiene sesión activa en Firebase O en modo Invitado/Demo
  bool get isAuthenticated => _isGuestMode || (_auth?.currentUser != null);

  /// Nombre para mostrar en el saludo y perfil
  String get userDisplayName {
    final curUser = _auth?.currentUser;
    if (curUser?.displayName != null && curUser!.displayName!.isNotEmpty) {
      return curUser.displayName!;
    }
    if (curUser?.email != null && curUser!.email!.isNotEmpty) {
      return curUser.email!.split('@').first;
    }
    if (_isGuestMode) {
      return _guestName;
    }
    return 'Usuario';
  }

  /// Inicialización de persistencia local
  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_isGuestMode) {
        _isGuestMode = prefs.getBool(_keyGuestMode) ?? false;
        _guestName = prefs.getString(_keyGuestName) ?? 'Invitado';
      }

      _auth?.authStateChanges().listen((user) {
        notifyListeners();
      });
    } catch (e) {
      debugPrint('[AuthNotifier] Error cargando preferencias: $e');
    }
  }

  /// Limpia cualquier mensaje de error
  void clearError() {
    _errorMessage = null;
    _suggestedAction = null;
    notifyListeners();
  }

  /// Iniciar sesión con Email y Contraseña
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    clearError();

    if (_auth == null) {
      _errorMessage = 'Servicio de autenticación no disponible. Puedes entrar en Modo Demo.';
      _suggestedAction = 'offline';
      _setLoading(false);
      return false;
    }

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _isGuestMode = false;
      await _saveGuestMode(false);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _translateFirebaseAuthError(e);
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        _suggestedAction = 'register';
      } else if (e.code == 'network-request-failed') {
        _suggestedAction = 'offline';
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
      _setLoading(false);
      return false;
    }
  }

  /// Registro de nueva cuenta
  Future<bool> registerWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    _setLoading(true);
    clearError();

    if (_auth == null) {
      _errorMessage = 'Servicio de autenticación no disponible. Puedes entrar en Modo Demo.';
      _suggestedAction = 'offline';
      _setLoading(false);
      return false;
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (name != null && name.trim().isNotEmpty && cred.user != null) {
        await cred.user!.updateDisplayName(name.trim());
      }

      if (cred.user != null && _firestore != null) {
        try {
          await _firestore.collection('users').doc(cred.user!.uid).set({
            'email': email.trim(),
            'name': name?.trim() ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'settings': {
              'theme': 'system',
              'notifications': true,
              'language': 'es',
            },
          });
        } catch (dbErr) {
          debugPrint('[AuthNotifier] Nota: No se pudo escribir doc de usuario en Firestore: $dbErr');
        }
      }

      _isGuestMode = false;
      await _saveGuestMode(false);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _translateFirebaseAuthError(e);
      if (e.code == 'network-request-failed') {
        _suggestedAction = 'offline';
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Error al registrar: $e';
      _setLoading(false);
      return false;
    }
  }

  /// Entrar en Modo Invitado / Demo local (100% garantizado)
  Future<void> enterGuestMode({String name = 'Invitado'}) async {
    _setLoading(true);
    clearError();

    _isGuestMode = true;
    _guestName = name;
    await _saveGuestMode(true, name);

    // Intentar también autenticación anónima en Firebase en segundo plano si está disponible
    if (_auth != null) {
      try {
        await _auth.signInAnonymously().timeout(const Duration(seconds: 3));
      } catch (_) {
        // Si falla o no hay conexión, no importa: el modo invitado local tiene prioridad
      }
    }

    _setLoading(false);
  }

  /// Cerrar sesión completa
  Future<void> signOut() async {
    _setLoading(true);
    _isGuestMode = false;
    _guestName = 'Invitado';
    await _saveGuestMode(false);

    if (_auth != null) {
      try {
        await _auth.signOut();
      } catch (e) {
        debugPrint('[AuthNotifier] Error al cerrar sesión en Firebase: $e');
      }
    }

    _setLoading(false);
  }

  // --- Helpers internos ---
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  Future<void> _saveGuestMode(bool isGuest, [String? name]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyGuestMode, isGuest);
      if (name != null) {
        await prefs.setString(_keyGuestName, name);
      }
    } catch (e) {
      debugPrint('[AuthNotifier] No se pudo guardar estado local: $e');
    }
  }

  String _translateFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe ninguna cuenta registrada con este correo electrónico.';
      case 'wrong-password':
        return 'La contraseña introducida es incorrecta.';
      case 'invalid-credential':
        return 'Credenciales no válidas o usuario no registrado aún.';
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta registrada. Pulsa en "Iniciar sesión".';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sin conexión con los servidores de Firebase. Puedes entrar en Modo Demo.';
      case 'user-disabled':
        return 'Esta cuenta ha sido inhabilitada temporalmente.';
      case 'too-many-requests':
        return 'Demasiados intentos erróneos. Inténtalo de nuevo más tarde.';
      case 'operation-not-allowed':
        return 'Este método de acceso no está habilitado en Firebase. Usa el Modo Demo.';
      default:
        return e.message ?? 'Ha ocurrido un problema al autenticar (${e.code}).';
    }
  }
}
