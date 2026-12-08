import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Representación de un resultado de Notion (base de datos o página creada)
class NotionResource {
  final String id;
  final String title;
  final String url;
  final String type; // 'page' | 'database'

  const NotionResource({
    required this.id,
    required this.title,
    required this.url,
    required this.type,
  });

  factory NotionResource.fromJson(Map<String, dynamic> json) {
    String title = 'Sin título';
    final properties = json['properties'] as Map<String, dynamic>?;

    if (properties != null) {
      for (final prop in properties.values) {
        if (prop is Map<String, dynamic> && prop['type'] == 'title') {
          final titleList = prop['title'] as List<dynamic>?;
          if (titleList != null && titleList.isNotEmpty) {
            title = titleList.first['plain_text'] as String? ?? title;
            break;
          }
        }
      }
    } else if (json['title'] is List) {
      final titleList = json['title'] as List<dynamic>;
      if (titleList.isNotEmpty) {
        title = titleList.first['plain_text'] as String? ?? title;
      }
    }

    return NotionResource(
      id: json['id'] as String? ?? '',
      title: title,
      url: json['url'] as String? ?? '',
      type: json['object'] as String? ?? 'page',
    );
  }
}

/// Conector real de Notion (§24 del Roadmap)
/// Utiliza la API oficial v1 de Notion para exportar notas, tareas y proyectos.
class NotionIntegrationService {
  static const String _prefsTokenKey = 'notion_api_token';
  static const String _prefsParentKey = 'notion_parent_page_id';
  static const String _baseUrl = 'https://api.notion.com/v1';
  static const String _notionVersion = '2022-06-28';

  final http.Client _client;
  String? _cachedToken;
  String? _cachedParentId;

  NotionIntegrationService({http.Client? client}) : _client = client ?? http.Client();

  /// Guarda el API Token y el ID de página/base de datos raíz opcional
  Future<void> configureCredentials({
    required String apiToken,
    String? defaultParentId,
  }) async {
    _cachedToken = apiToken.trim();
    _cachedParentId = defaultParentId?.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsTokenKey, _cachedToken!);
      if (_cachedParentId != null && _cachedParentId!.isNotEmpty) {
        await prefs.setString(_prefsParentKey, _cachedParentId!);
      } else {
        await prefs.remove(_prefsParentKey);
      }
    } catch (e) {
      debugPrint('NotionIntegrationService: Error guardando credenciales: $e');
    }
  }

  /// Recupera el API Token configurado
  Future<String?> getApiToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) return _cachedToken;
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedToken = prefs.getString(_prefsTokenKey);
      return _cachedToken;
    } catch (_) {
      return null;
    }
  }

  /// Recupera el ID de página/base de datos padre por defecto
  Future<String?> getDefaultParentId() async {
    if (_cachedParentId != null && _cachedParentId!.isNotEmpty) return _cachedParentId;
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedParentId = prefs.getString(_prefsParentKey);
      return _cachedParentId;
    } catch (_) {
      return null;
    }
  }

  /// Elimina las credenciales guardadas
  Future<void> clearCredentials() async {
    _cachedToken = null;
    _cachedParentId = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsTokenKey);
      await prefs.remove(_prefsParentKey);
    } catch (_) {}
  }

  /// Comprueba si hay un token válido configurado
  Future<bool> isConfigured() async {
    final token = await getApiToken();
    return token != null && token.isNotEmpty;
  }

  Map<String, String> _buildHeaders(String token) => {
        'Authorization': 'Bearer $token',
        'Notion-Version': _notionVersion,
        'Content-Type': 'application/json',
      };

  /// Lista las bases de datos accesibles en el workspace de Notion
  Future<List<NotionResource>> listDatabases() async {
    final token = await getApiToken();
    if (token == null || token.isEmpty) return [];

    final uri = Uri.parse('$_baseUrl/search');
    final body = {
      'filter': {'value': 'database', 'property': 'object'},
      'page_size': 20,
    };

    try {
      final response = await _client.post(
        uri,
        headers: _buildHeaders(token),
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final results = decoded['results'] as List<dynamic>? ?? [];
        return results
            .map((r) => NotionResource.fromJson(r as Map<String, dynamic>))
            .toList();
      } else {
        debugPrint('NotionIntegrationService listDatabases error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('NotionIntegrationService listDatabases excepción: $e');
      return [];
    }
  }

  /// Exporta una nota a Notion como una página con bloques de texto
  Future<NotionResource?> exportNote({
    required String title,
    required String content,
    String? parentPageId,
  }) async {
    final token = await getApiToken();
    if (token == null || token.isEmpty) return null;

    final parentId = parentPageId ?? await getDefaultParentId();
    if (parentId == null || parentId.isEmpty) {
      debugPrint('NotionIntegrationService: Se requiere un parentPageId para crear una página');
      return null;
    }

    final uri = Uri.parse('$_baseUrl/pages');

    // Dividir contenido en párrafos
    final paragraphs = content
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((p) => {
              'object': 'block',
              'type': 'paragraph',
              'paragraph': {
                'rich_text': [
                  {
                    'type': 'text',
                    'text': {'content': p.trim()},
                  }
                ]
              }
            })
        .toList();

    final body = {
      'parent': {'page_id': parentId},
      'properties': {
        'title': [
          {
            'text': {'content': title}
          }
        ]
      },
      'children': paragraphs,
    };

    try {
      final response = await _client.post(
        uri,
        headers: _buildHeaders(token),
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return NotionResource.fromJson(decoded);
      } else {
        debugPrint('NotionIntegrationService exportNote error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('NotionIntegrationService exportNote excepción: $e');
      return null;
    }
  }

  /// Exporta una tarea a Notion como elemento con casilla de verificación
  Future<NotionResource?> exportTask({
    required String title,
    bool isCompleted = false,
    DateTime? dueDate,
    String? parentPageId,
  }) async {
    final token = await getApiToken();
    if (token == null || token.isEmpty) return null;

    final parentId = parentPageId ?? await getDefaultParentId();
    if (parentId == null || parentId.isEmpty) return null;

    final uri = Uri.parse('$_baseUrl/pages');

    final children = <Map<String, dynamic>>[
      {
        'object': 'block',
        'type': 'to_do',
        'to_do': {
          'rich_text': [
            {
              'type': 'text',
              'text': {'content': title}
            }
          ],
          'checked': isCompleted,
        }
      }
    ];

    if (dueDate != null) {
      children.add({
        'object': 'block',
        'type': 'paragraph',
        'paragraph': {
          'rich_text': [
            {
              'type': 'text',
              'text': {'content': '📅 Fecha límite: ${dueDate.day}/${dueDate.month}/${dueDate.year}'}
            }
          ]
        }
      });
    }

    final body = {
      'parent': {'page_id': parentId},
      'properties': {
        'title': [
          {
            'text': {'content': 'Tarea: $title'}
          }
        ]
      },
      'children': children,
    };

    try {
      final response = await _client.post(
        uri,
        headers: _buildHeaders(token),
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return NotionResource.fromJson(decoded);
      } else {
        debugPrint('NotionIntegrationService exportTask error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('NotionIntegrationService exportTask excepción: $e');
      return null;
    }
  }

  /// Exporta un proyecto completo con sus tareas y notas asociadas
  Future<NotionResource?> exportProject({
    required String title,
    required List<String> tasks,
    required List<String> notes,
    String? parentPageId,
  }) async {
    final token = await getApiToken();
    if (token == null || token.isEmpty) return null;

    final parentId = parentPageId ?? await getDefaultParentId();
    if (parentId == null || parentId.isEmpty) return null;

    final children = <Map<String, dynamic>>[];

    // Encabezado de tareas
    if (tasks.isNotEmpty) {
      children.add({
        'object': 'block',
        'type': 'heading_2',
        'heading_2': {
          'rich_text': [
            {'type': 'text', 'text': {'content': '✅ Tareas'}}
          ]
        }
      });

      for (final t in tasks) {
        children.add({
          'object': 'block',
          'type': 'to_do',
          'to_do': {
            'rich_text': [
              {'type': 'text', 'text': {'content': t}}
            ],
            'checked': false,
          }
        });
      }
    }

    // Encabezado de notas
    if (notes.isNotEmpty) {
      children.add({
        'object': 'block',
        'type': 'heading_2',
        'heading_2': {
          'rich_text': [
            {'type': 'text', 'text': {'content': '📝 Notas'}}
          ]
        }
      });

      for (final n in notes) {
        children.add({
          'object': 'block',
          'type': 'bulleted_list_item',
          'bulleted_list_item': {
            'rich_text': [
              {'type': 'text', 'text': {'content': n}}
            ]
          }
        });
      }
    }

    final uri = Uri.parse('$_baseUrl/pages');
    final body = {
      'parent': {'page_id': parentId},
      'properties': {
        'title': [
          {
            'text': {'content': 'Proyecto: $title'}
          }
        ]
      },
      'children': children,
    };

    try {
      final response = await _client.post(
        uri,
        headers: _buildHeaders(token),
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return NotionResource.fromJson(decoded);
      } else {
        debugPrint('NotionIntegrationService exportProject error ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('NotionIntegrationService exportProject excepción: $e');
      return null;
    }
  }
}

