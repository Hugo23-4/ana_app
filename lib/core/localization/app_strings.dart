import 'package:flutter/widgets.dart';

/// Catálogo de cadenas de texto internacionalizadas (§35 del Roadmap)
/// Soporta Español ('es') como idioma principal e Inglés ('en')
class AppStrings {
  static const String keyAppTitle = 'app_title';
  static const String keyToday = 'today';
  static const String keyTasks = 'tasks';
  static const String keyShopping = 'shopping';
  static const String keyCalendar = 'calendar';
  static const String keyFinances = 'finances';
  static const String keyNotes = 'notes';
  static const String keyProjects = 'projects';
  static const String keyFocus = 'focus';
  static const String keyHabla = 'habla';
  static const String keyWeeklyReview = 'weekly_review';
  static const String keyPlanMyDay = 'plan_my_day';
  static const String keyAutomations = 'automations';
  static const String keyIntegrations = 'integrations';
  static const String keySettings = 'settings';
  static const String keyPrivacy = 'privacy';
  static const String keyQuickCapture = 'quick_capture';
  static const String keyQuickCaptureHint = 'quick_capture_hint';
  static const String keySyncSynced = 'sync_synced';
  static const String keySyncOffline = 'sync_offline';
  static const String keySyncSyncing = 'sync_syncing';
  static const String keySave = 'save';
  static const String keyCancel = 'cancel';
  static const String keyDelete = 'delete';
  static const String keyConfirm = 'confirm';
  static const String keySearch = 'search';
  static const String keyLanguage = 'language';

  static const Map<String, Map<String, String>> _localizedValues = {
    'es': {
      keyAppTitle: 'Ana',
      keyToday: 'Today • Ana',
      keyTasks: 'Tareas',
      keyShopping: 'Compras',
      keyCalendar: 'Calendario',
      keyFinances: 'Finanzas',
      keyNotes: 'Notas',
      keyProjects: 'Proyectos',
      keyFocus: 'Focus',
      keyHabla: 'H.A.B.L.A.',
      keyWeeklyReview: 'Revisión semanal',
      keyPlanMyDay: 'Planificar mi día',
      keyAutomations: 'Automatizaciones',
      keyIntegrations: 'Integraciones',
      keySettings: 'Ajustes',
      keyPrivacy: 'Privacidad',
      keyQuickCapture: 'Cuéntaselo a Ana',
      keyQuickCaptureHint: 'Habla o escribe libremente; Ana lo organiza',
      keySyncSynced: 'Sincronizado con la nube',
      keySyncOffline: 'Modo sin conexión • Guardado localmente',
      keySyncSyncing: 'Sincronizando con Firebase...',
      keySave: 'Guardar',
      keyCancel: 'Cancelar',
      keyDelete: 'Eliminar',
      keyConfirm: 'Confirmar',
      keySearch: 'Buscar en todo Ana',
      keyLanguage: 'Idioma / Language',
    },
    'en': {
      keyAppTitle: 'Ana',
      keyToday: 'Today • Ana',
      keyTasks: 'Tasks',
      keyShopping: 'Shopping',
      keyCalendar: 'Calendar',
      keyFinances: 'Finances',
      keyNotes: 'Notes',
      keyProjects: 'Projects',
      keyFocus: 'Focus',
      keyHabla: 'H.A.B.L.A.',
      keyWeeklyReview: 'Weekly Review',
      keyPlanMyDay: 'Plan My Day',
      keyAutomations: 'Automations',
      keyIntegrations: 'Integrations',
      keySettings: 'Settings',
      keyPrivacy: 'Privacy',
      keyQuickCapture: 'Tell Ana',
      keyQuickCaptureHint: 'Speak or type freely; Ana will organize it',
      keySyncSynced: 'Synced with cloud',
      keySyncOffline: 'Offline mode • Saved locally',
      keySyncSyncing: 'Syncing with Firebase...',
      keySave: 'Save',
      keyCancel: 'Cancel',
      keyDelete: 'Delete',
      keyConfirm: 'Confirm',
      keySearch: 'Search across Ana',
      keyLanguage: 'Language / Idioma',
    },
  };

  /// Obtiene la traducción de una clave para el idioma especificado o español por defecto
  static String get(String key, {String lang = 'es'}) {
    final languageMap = _localizedValues[lang] ?? _localizedValues['es']!;
    return languageMap[key] ?? key;
  }

  /// Obtiene la traducción detectando el Locale actual del contexto
  static String tr(BuildContext context, String key) {
    final locale = Localizations.maybeLocaleOf(context);
    final lang = locale?.languageCode ?? 'es';
    return get(key, lang: lang);
  }
}
