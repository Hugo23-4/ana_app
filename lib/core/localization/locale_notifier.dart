import 'package:flutter/material.dart';
import '../services/memory_privacy_service.dart';

/// Notifier para la gestión reactiva del idioma de la aplicación (§35 del Roadmap)
class LocaleNotifier extends ChangeNotifier {
  Locale _locale = const Locale('es');

  LocaleNotifier() {
    _loadLocale();
  }

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isSpanish => _locale.languageCode == 'es';

  Future<void> _loadLocale() async {
    final settings = await MemoryPrivacyService.loadSettings();
    final langCode = settings[MemoryPrivacyService.keyAppLanguage] as String? ?? 'es';
    _locale = Locale(langCode);
    notifyListeners();
  }

  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
    await MemoryPrivacyService.saveString(
      MemoryPrivacyService.keyAppLanguage,
      newLocale.languageCode,
    );
  }

  Future<void> toggleLanguage() async {
    final next = isSpanish ? const Locale('en') : const Locale('es');
    await setLocale(next);
  }
}
