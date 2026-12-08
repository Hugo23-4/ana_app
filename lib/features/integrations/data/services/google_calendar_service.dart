import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Resultado estructurado de un evento de Google Calendar
class GoogleCalendarEvent {
  final String id;
  final String title;
  final String? description;
  final String? location;
  final DateTime startTime;
  final DateTime endTime;
  final String? htmlLink;

  const GoogleCalendarEvent({
    required this.id,
    required this.title,
    this.description,
    this.location,
    required this.startTime,
    required this.endTime,
    this.htmlLink,
  });

  factory GoogleCalendarEvent.fromJson(Map<String, dynamic> json) {
    final startMap = json['start'] as Map<String, dynamic>? ?? {};
    final endMap = json['end'] as Map<String, dynamic>? ?? {};

    final startStr = startMap['dateTime'] ?? startMap['date'];
    final endStr = endMap['dateTime'] ?? endMap['date'];

    final start = startStr != null ? DateTime.tryParse(startStr) ?? DateTime.now() : DateTime.now();
    final end = endStr != null ? DateTime.tryParse(endStr) ?? start.add(const Duration(hours: 1)) : start.add(const Duration(hours: 1));

    return GoogleCalendarEvent(
      id: json['id'] as String? ?? '',
      title: json['summary'] as String? ?? '(Sin título)',
      description: json['description'] as String?,
      location: json['location'] as String?,
      startTime: start,
      endTime: end,
      htmlLink: json['htmlLink'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'summary': title,
        if (description != null) 'description': description,
        if (location != null) 'location': location,
        'start': {'dateTime': startTime.toIso8601String()},
        'end': {'dateTime': endTime.toIso8601String()},
      };
}

/// Conector real de Google Calendar (§24 del Roadmap)
/// Utiliza Google Calendar API v3 con soporte para OAuth2 Bearer tokens.
class GoogleCalendarService {
  static const String _prefsTokenKey = 'google_calendar_oauth_token';
  static const String _baseUrl = 'https://www.googleapis.com/calendar/v3';

  final http.Client _client;
  String? _cachedToken;

  GoogleCalendarService({http.Client? client}) : _client = client ?? http.Client();

  /// Guarda el token OAuth2 localmente
  Future<void> setOAuthToken(String token) async {
    _cachedToken = token.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsTokenKey, _cachedToken!);
    } catch (e) {
      debugPrint('GoogleCalendarService: Error guardando token en SharedPreferences: $e');
    }
  }

  /// Recupera el token guardado
  Future<String?> getOAuthToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) return _cachedToken;
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedToken = prefs.getString(_prefsTokenKey);
      return _cachedToken;
    } catch (e) {
      return null;
    }
  }

  /// Elimina las credenciales guardadas (desconectar)
  Future<void> clearCredentials() async {
    _cachedToken = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsTokenKey);
    } catch (_) {}
  }

  /// Comprueba si hay credenciales configuradas
  Future<bool> isConfigured() async {
    final token = await getOAuthToken();
    return token != null && token.isNotEmpty;
  }

  /// Obtiene los eventos de la agenda principal del usuario
  Future<List<GoogleCalendarEvent>> fetchEvents({
    DateTime? timeMin,
    DateTime? timeMax,
    int maxResults = 25,
  }) async {
    final token = await getOAuthToken();
    if (token == null || token.isEmpty) {
      return [];
    }

    final queryParams = <String, String>{
      'singleEvents': 'true',
      'orderBy': 'startTime',
      'maxResults': maxResults.toString(),
      if (timeMin != null) 'timeMin': timeMin.toUtc().toIso8601String(),
      if (timeMax != null) 'timeMax': timeMax.toUtc().toIso8601String(),
    };

    final uri = Uri.parse('$_baseUrl/calendars/primary/events').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final items = decoded['items'] as List<dynamic>? ?? [];
        return items
            .map((item) => GoogleCalendarEvent.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        debugPrint('GoogleCalendarService: Error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('GoogleCalendarService: Excepción de red: $e');
      return [];
    }
  }

  /// Crea un nuevo evento en Google Calendar
  Future<GoogleCalendarEvent?> createEvent({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
  }) async {
    final token = await getOAuthToken();
    if (token == null || token.isEmpty) return null;

    final uri = Uri.parse('$_baseUrl/calendars/primary/events');

    final body = {
      'summary': title,
      if (description != null) 'description': description,
      if (location != null) 'location': location,
      'start': {
        'dateTime': startTime.toIso8601String(),
        'timeZone': DateTime.now().timeZoneName,
      },
      'end': {
        'dateTime': endTime.toIso8601String(),
        'timeZone': DateTime.now().timeZoneName,
      },
    };

    try {
      final response = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return GoogleCalendarEvent.fromJson(decoded);
      } else {
        debugPrint('GoogleCalendarService createEvent Error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('GoogleCalendarService createEvent Excepción: $e');
      return null;
    }
  }

  /// Elimina un evento de Google Calendar
  Future<bool> deleteEvent(String eventId) async {
    final token = await getOAuthToken();
    if (token == null || token.isEmpty) return false;

    final uri = Uri.parse('$_baseUrl/calendars/primary/events/$eventId');

    try {
      final response = await _client.delete(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

