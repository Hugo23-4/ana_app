import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ana_app/features/integrations/data/services/google_calendar_service.dart';
import 'package:ana_app/features/integrations/data/services/notion_integration_service.dart';
import 'package:ana_app/features/integrations/data/repositories/integrations_repository_impl.dart';
import 'package:ana_app/features/integrations/presentation/notifiers/integrations_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GoogleCalendarService Tests (§24)', () {
    test('Configura y recupera token OAuth2 correctamente', () async {
      final service = GoogleCalendarService();
      expect(await service.isConfigured(), isFalse);

      await service.setOAuthToken('test_token_ya29');
      expect(await service.isConfigured(), isTrue);
      expect(await service.getOAuthToken(), equals('test_token_ya29'));

      await service.clearCredentials();
      expect(await service.isConfigured(), isFalse);
    });

    test('fetchEvents devuelve lista vacía si no hay token configurado', () async {
      final service = GoogleCalendarService();
      final events = await service.fetchEvents();
      expect(events, isEmpty);
    });

    test('fetchEvents parsea eventos correctamente desde respuesta de la API v3', () async {
      final mockResponse = {
        'items': [
          {
            'id': 'evt_1',
            'summary': 'Reunión de Estrategia',
            'description': 'Revisar objetivos del Q4',
            'location': 'Sala Virtual',
            'start': {'dateTime': '2026-11-20T10:00:00Z'},
            'end': {'dateTime': '2026-11-20T11:00:00Z'},
            'htmlLink': 'https://calendar.google.com/event?eid=123',
          },
          {
            'id': 'evt_2',
            'summary': 'Cita Médica',
            'start': {'date': '2026-11-21'},
            'end': {'date': '2026-11-21'},
          }
        ]
      };

      final client = MockClient((request) async {
        expect(request.headers['Authorization'], equals('Bearer valid_token'));
        expect(request.url.path, contains('/calendars/primary/events'));
        return http.Response(json.encode(mockResponse), 200);
      });

      final service = GoogleCalendarService(client: client);
      await service.setOAuthToken('valid_token');

      final events = await service.fetchEvents();
      expect(events.length, equals(2));
      expect(events.first.title, equals('Reunión de Estrategia'));
      expect(events.first.location, equals('Sala Virtual'));
      expect(events[1].title, equals('Cita Médica'));
    });

    test('createEvent envía payload correcto y devuelve evento creado', () async {
      final client = MockClient((request) async {
        expect(request.method, equals('POST'));
        final body = json.decode(request.body) as Map<String, dynamic>;
        expect(body['summary'], equals('Dentista'));
        expect(body['description'], equals('Revisión semestral'));

        final created = {
          'id': 'new_evt_99',
          'summary': body['summary'],
          'description': body['description'],
          'start': body['start'],
          'end': body['end'],
        };
        return http.Response(json.encode(created), 200);
      });

      final service = GoogleCalendarService(client: client);
      await service.setOAuthToken('valid_token');

      final start = DateTime(2026, 11, 25, 16, 0);
      final end = start.add(const Duration(hours: 1));

      final created = await service.createEvent(
        title: 'Dentista',
        description: 'Revisión semestral',
        startTime: start,
        endTime: end,
      );

      expect(created, isNotNull);
      expect(created!.id, equals('new_evt_99'));
      expect(created.title, equals('Dentista'));
    });

    test('deleteEvent devuelve true con código 204', () async {
      final client = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        return http.Response('', 204);
      });

      final service = GoogleCalendarService(client: client);
      await service.setOAuthToken('valid_token');

      final success = await service.deleteEvent('evt_to_remove');
      expect(success, isTrue);
    });
  });

  group('NotionIntegrationService Tests (§24)', () {
    test('Configura y recupera credenciales de Notion correctamente', () async {
      final service = NotionIntegrationService();
      expect(await service.isConfigured(), isFalse);

      await service.configureCredentials(
        apiToken: 'secret_abc123',
        defaultParentId: 'page_root_456',
      );

      expect(await service.isConfigured(), isTrue);
      expect(await service.getApiToken(), equals('secret_abc123'));
      expect(await service.getDefaultParentId(), equals('page_root_456'));

      await service.clearCredentials();
      expect(await service.isConfigured(), isFalse);
    });

    test('listDatabases parsea bases de datos de Notion', () async {
      final mockSearchResponse = {
        'results': [
          {
            'object': 'database',
            'id': 'db_tasks_1',
            'url': 'https://notion.so/db_tasks_1',
            'title': [
              {'plain_text': 'Tareas de Ana'}
            ]
          }
        ]
      };

      final client = MockClient((request) async {
        expect(request.headers['Authorization'], equals('Bearer secret_key'));
        expect(request.headers['Notion-Version'], equals('2022-06-28'));
        return http.Response(json.encode(mockSearchResponse), 200);
      });

      final service = NotionIntegrationService(client: client);
      await service.configureCredentials(apiToken: 'secret_key');

      final databases = await service.listDatabases();
      expect(databases.length, equals(1));
      expect(databases.first.title, equals('Tareas de Ana'));
      expect(databases.first.type, equals('database'));
    });

    test('exportNote crea bloques de párrafo en Notion', () async {
      final client = MockClient((request) async {
        final body = json.decode(request.body) as Map<String, dynamic>;
        expect(body['parent']['page_id'], equals('parent_123'));
        final children = body['children'] as List<dynamic>;
        expect(children.length, equals(2)); // 2 líneas con texto

        final created = {
          'object': 'page',
          'id': 'new_page_77',
          'url': 'https://notion.so/new_page_77',
          'properties': {
            'title': {
              'type': 'title',
              'title': [
                {'plain_text': 'Ideas del Proyecto'}
              ]
            }
          }
        };
        return http.Response(json.encode(created), 200);
      });

      final service = NotionIntegrationService(client: client);
      await service.configureCredentials(
        apiToken: 'secret_key',
        defaultParentId: 'parent_123',
      );

      final resource = await service.exportNote(
        title: 'Ideas del Proyecto',
        content: 'Primera línea importante\nSegunda línea de nota',
      );

      expect(resource, isNotNull);
      expect(resource!.id, equals('new_page_77'));
      expect(resource.title, equals('Ideas del Proyecto'));
    });

    test('exportTask genera bloque to_do en Notion', () async {
      final client = MockClient((request) async {
        final body = json.decode(request.body) as Map<String, dynamic>;
        final children = body['children'] as List<dynamic>;
        expect(children.first['type'], equals('to_do'));
        expect(children.first['to_do']['checked'], isFalse);

        final created = {
          'object': 'page',
          'id': 'task_page_88',
          'url': 'https://notion.so/task_page_88',
        };
        return http.Response(json.encode(created), 201);
      });

      final service = NotionIntegrationService(client: client);
      await service.configureCredentials(
        apiToken: 'secret_key',
        defaultParentId: 'parent_123',
      );

      final resource = await service.exportTask(
        title: 'Comprar repuestos',
        isCompleted: false,
        dueDate: DateTime(2026, 12, 1),
      );

      expect(resource, isNotNull);
      expect(resource!.id, equals('task_page_88'));
    });
  });

  group('IntegrationsRepository & Notifier Real Connectors Tests', () {
    test('IntegrationsNotifier gestiona sincronización de Google Calendar reactivamente', () async {
      final mockGCalEvents = [
        GoogleCalendarEvent(
          id: 'g_1',
          title: 'Conferencia Tech',
          startTime: DateTime.now().add(const Duration(days: 1)),
          endTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
        )
      ];

      final gcalClient = MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            json.encode({
              'items': [mockGCalEvents.first.toJson()]
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      });

      final gcalService = GoogleCalendarService(client: gcalClient);
      final repo = IntegrationsRepositoryImpl(googleCalendarService: gcalService);
      final notifier = IntegrationsNotifier(repository: repo);

      expect(notifier.googleEvents, isEmpty);
      expect(notifier.isSyncingGoogle, isFalse);

      await notifier.configureGoogleCalendarToken('my_test_oauth_token');
      expect(notifier.googleEvents.length, equals(1));
      expect(notifier.googleEvents.first.title, equals('Conferencia Tech'));
    });
  });
}

