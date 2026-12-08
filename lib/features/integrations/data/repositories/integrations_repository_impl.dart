import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/integration_account.dart';
import '../../domain/entities/weather_info.dart';
import '../../domain/entities/news_item.dart';
import '../../domain/repositories/integrations_repository.dart';
import '../models/integration_account_model.dart';
import '../services/weather_integration_service.dart';
import '../services/news_integration_service.dart';
import '../services/google_calendar_service.dart';
import '../services/notion_integration_service.dart';

class IntegrationsRepositoryImpl implements IntegrationsRepository {
  final FirebaseFirestore? _customFirestore;
  final FirebaseAuth? _customAuth;
  final WeatherIntegrationService _weatherService;
  final NewsIntegrationService _newsService;
  final GoogleCalendarService _googleCalendarService;
  final NotionIntegrationService _notionService;

  IntegrationsRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    WeatherIntegrationService? weatherService,
    NewsIntegrationService? newsService,
    GoogleCalendarService? googleCalendarService,
    NotionIntegrationService? notionService,
  }) : _customFirestore = firestore,
       _customAuth = auth,
       _weatherService = weatherService ?? WeatherIntegrationService(),
       _newsService = newsService ?? NewsIntegrationService(),
       _googleCalendarService =
           googleCalendarService ?? GoogleCalendarService(),
       _notionService = notionService ?? NotionIntegrationService();

  FirebaseFirestore get _firestore =>
      _customFirestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  @override
  GoogleCalendarService get googleCalendarService => _googleCalendarService;

  @override
  NotionIntegrationService get notionService => _notionService;

  String get _currentUserId {
    try {
      return _auth.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  CollectionReference get _integrationsCollection => _firestore
      .collection('users')
      .doc(_currentUserId)
      .collection('integrations');

  static List<IntegrationAccount> get defaultIntegrations => [
    const IntegrationAccount(
      id: 'int_google_cal',
      name: 'Google Calendar',
      type: IntegrationType.googleCalendar,
      description:
          'Sincronización bidireccional de eventos y citas personales.',
      iconEmoji: '📅',
      isConnected: false,
      permissions: ['Lectura de eventos', 'Creación de eventos'],
    ),
    const IntegrationAccount(
      id: 'int_apple_cal',
      name: 'Apple Calendar',
      type: IntegrationType.appleCalendar,
      description:
          'Integración con calendarios de iCloud y dispositivos Apple.',
      iconEmoji: '🍏',
      isConnected: false,
      permissions: ['Lectura de eventos'],
    ),
    const IntegrationAccount(
      id: 'int_outlook_cal',
      name: 'Microsoft Outlook',
      type: IntegrationType.outlook,
      description: 'Acceso a reuniones y agenda de trabajo corporativa.',
      iconEmoji: '💼',
      isConnected: false,
      permissions: ['Lectura de agenda'],
    ),
    const IntegrationAccount(
      id: 'int_weather',
      name: 'Previsión Meteorológica',
      type: IntegrationType.weather,
      description:
          'Alertas climáticas en eventos al aire libre y briefing matutino (§22).',
      iconEmoji: '🌤️',
      isConnected: true,
      permissions: ['Ubicación aproximada'],
    ),
    const IntegrationAccount(
      id: 'int_news',
      name: 'Briefing Informativo',
      type: IntegrationType.news,
      description:
          '3 titulares clave de tecnología, mercados y ciencia sin rastreo (§21).',
      iconEmoji: '📰',
      isConnected: true,
      permissions: ['Intereses generales'],
    ),
    const IntegrationAccount(
      id: 'int_notion',
      name: 'Notion',
      type: IntegrationType.notion,
      description:
          'Exportación de proyectos, notas y planes a páginas de Notion.',
      iconEmoji: '📓',
      isConnected: false,
      permissions: ['Creación de páginas'],
    ),
    const IntegrationAccount(
      id: 'int_todoist',
      name: 'Todoist',
      type: IntegrationType.todoist,
      description: 'Sincronización complementaria de tareas pendientes.',
      iconEmoji: '✅',
      isConnected: false,
      permissions: ['Lectura y escritura de tareas'],
    ),
  ];

  @override
  Stream<List<IntegrationAccount>> getIntegrations() {
    if (_currentUserId.isEmpty) {
      return Stream.value(defaultIntegrations);
    }

    return _integrationsCollection.snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return defaultIntegrations;
      }

      final dbItems =
          snapshot.docs
              .map((doc) => IntegrationAccountModel.fromFirestore(doc))
              .toList();
      final Map<String, IntegrationAccount> map = {
        for (final def in defaultIntegrations) def.id: def,
      };

      for (final item in dbItems) {
        map[item.id] = item;
      }

      return map.values.toList();
    });
  }

  @override
  Future<void> toggleIntegration(String integrationId, bool isConnected) async {
    if (_currentUserId.isEmpty) return;

    final target = defaultIntegrations.firstWhere(
      (i) => i.id == integrationId,
      orElse:
          () => IntegrationAccount(
            id: integrationId,
            name: 'Integración',
            type: IntegrationType.googleCalendar,
            description: '',
            iconEmoji: '🔌',
          ),
    );

    final updated = target.copyWith(
      isConnected: isConnected,
      lastSyncedAt: isConnected ? DateTime.now() : null,
    );

    final model = IntegrationAccountModel.fromEntity(updated);
    await _integrationsCollection.doc(integrationId).set(model.toFirestore());

    // Si se desconecta, borrar credenciales locales de seguridad
    if (!isConnected) {
      if (integrationId == 'int_google_cal') {
        await _googleCalendarService.clearCredentials();
      } else if (integrationId == 'int_notion') {
        await _notionService.clearCredentials();
      }
    }
  }

  @override
  Future<WeatherInfo?> getWeatherContext({String? city}) async {
    return _weatherService.fetchCurrentWeather(city: city);
  }

  @override
  Future<List<NewsItem>> getNewsBriefing({int limit = 3}) async {
    return _newsService.fetchCuratedBriefing(limit: limit);
  }

  // ─── Conectores Reales (§24) ─────────────────────────────────────────────

  @override
  Future<List<GoogleCalendarEvent>> fetchGoogleCalendarEvents({
    DateTime? timeMin,
    DateTime? timeMax,
  }) {
    return _googleCalendarService.fetchEvents(
      timeMin: timeMin,
      timeMax: timeMax,
    );
  }

  @override
  Future<GoogleCalendarEvent?> createGoogleCalendarEvent({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
  }) {
    return _googleCalendarService.createEvent(
      title: title,
      startTime: startTime,
      endTime: endTime,
      description: description,
      location: location,
    );
  }

  @override
  Future<void> configureGoogleCalendarToken(String token) {
    return _googleCalendarService.setOAuthToken(token);
  }

  @override
  Future<NotionResource?> exportNoteToNotion({
    required String title,
    required String content,
    String? parentPageId,
  }) {
    return _notionService.exportNote(
      title: title,
      content: content,
      parentPageId: parentPageId,
    );
  }

  @override
  Future<NotionResource?> exportTaskToNotion({
    required String title,
    bool isCompleted = false,
    DateTime? dueDate,
    String? parentPageId,
  }) {
    return _notionService.exportTask(
      title: title,
      isCompleted: isCompleted,
      dueDate: dueDate,
      parentPageId: parentPageId,
    );
  }

  @override
  Future<void> configureNotionCredentials({
    required String apiToken,
    String? defaultParentId,
  }) {
    return _notionService.configureCredentials(
      apiToken: apiToken,
      defaultParentId: defaultParentId,
    );
  }
}
