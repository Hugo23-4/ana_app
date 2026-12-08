import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio centralizado de Privacidad, Memoria y Exportación de Datos (§13 y §28 del Roadmap).
///
/// Gestiona la separación estricta entre:
/// 1. Memoria de la App (ajustes funcionales y de interfaz).
/// 2. Memoria del Asistente (contexto y preferencias aprendidas de forma transparente).
/// 3. Memoria de H.A.B.L.A. (controles reforzados, retención y modo efímero sin rastro).
/// 4. Exportación soberana de datos (derecho a la portabilidad).
class MemoryPrivacyService {
  static const String keyPushToTalk = 'app_push_to_talk';
  static const String keyTtsSpeed = 'app_tts_speed';
  static const String keyConciseStyle = 'assistant_concise_style';
  static const String keyAllowBridge = 'assistant_allow_bridge';
  static const String keyAssistantMemories = 'assistant_learned_memories';
  static const String keyHablaEphemeral = 'habla_ephemeral_mode';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyAppLanguage = 'app_language';

  /// Carga todos los ajustes de memoria y preferencias locales.
  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      keyPushToTalk: prefs.getBool(keyPushToTalk) ?? true,
      keyTtsSpeed: prefs.getDouble(keyTtsSpeed) ?? 0.85,
      keyConciseStyle: prefs.getBool(keyConciseStyle) ?? false,
      keyAllowBridge: prefs.getBool(keyAllowBridge) ?? true,
      keyAssistantMemories: prefs.getStringList(keyAssistantMemories) ?? [
        'Preferencia: Respuestas empáticas y estructuradas',
        'Horario habitual de planificación: Mañanas (08:00 - 10:00)',
      ],
      keyHablaEphemeral: prefs.getBool(keyHablaEphemeral) ?? false,
      keyThemeMode: prefs.getString(keyThemeMode) ?? 'system',
      keyAppLanguage: prefs.getString(keyAppLanguage) ?? 'es',
    };
  }

  /// Guarda una preferencia booleana o numérica.
  static Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<void> saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }

  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// Añade una nota contextual a la memoria del Asistente.
  static Future<List<String>> addAssistantMemory(String memory) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(keyAssistantMemories) ?? [];
    if (memory.trim().isNotEmpty && !list.contains(memory.trim())) {
      list.add(memory.trim());
      await prefs.setStringList(keyAssistantMemories, list);
    }
    return list;
  }

  /// Elimina una nota contextual específica de la memoria del Asistente.
  static Future<List<String>> removeAssistantMemory(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(keyAssistantMemories) ?? [];
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      await prefs.setStringList(keyAssistantMemories, list);
    }
    return list;
  }

  /// Borra toda la memoria aprendida del Asistente (Derecho al olvido).
  static Future<void> clearAssistantMemories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(keyAssistantMemories, []);
  }

  /// Genera una exportación estructurada en JSON de los datos del usuario (§28).
  static String exportUserDataJson({
    required String userId,
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> shoppingItems,
    required List<Map<String, dynamic>> finances,
    required List<Map<String, dynamic>> events,
    required List<Map<String, dynamic>> notes,
    required List<Map<String, dynamic>> projects,
    required List<Map<String, dynamic>> journalEntries,
    required Map<String, dynamic> focusStats,
  }) {
    final payload = {
      'app': 'Ana App - Asistente Personal y Bienestar 2026+',
      'version': '1.0.0',
      'exportTimestamp': DateTime.now().toIso8601String(),
      'userId': userId,
      'summary': {
        'totalTasks': tasks.length,
        'totalShoppingItems': shoppingItems.length,
        'totalFinances': finances.length,
        'totalEvents': events.length,
        'totalNotes': notes.length,
        'totalProjects': projects.length,
        'totalJournalEntries': journalEntries.length,
      },
      'focus': focusStats,
      'tasks': tasks,
      'shopping': shoppingItems,
      'finances': finances,
      'calendar': events,
      'notes': notes,
      'projects': projects,
      'emotionalJournal': journalEntries,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
