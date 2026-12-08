import '../entities/integration_account.dart';
import '../entities/weather_info.dart';
import '../entities/news_item.dart';
import '../../data/services/google_calendar_service.dart';
import '../../data/services/notion_integration_service.dart';

abstract class IntegrationsRepository {
  /// Obtiene el flujo reactivo de los servicios e integraciones externas.
  Stream<List<IntegrationAccount>> getIntegrations();

  /// Conecta o revoca el acceso a una integración externa con consentimiento.
  Future<void> toggleIntegration(String integrationId, bool isConnected);

  /// Obtiene la información meteorológica contextual si la integración está activa.
  Future<WeatherInfo?> getWeatherContext({String? city});

  /// Obtiene el briefing de noticias clave (máximo 3 titulares, §21 del Roadmap).
  Future<List<NewsItem>> getNewsBriefing({int limit = 3});

  // ─── Conectores Reales (§24 del Roadmap) ─────────────────────────────────

  /// Obtiene eventos de Google Calendar del usuario si está conectado
  Future<List<GoogleCalendarEvent>> fetchGoogleCalendarEvents({
    DateTime? timeMin,
    DateTime? timeMax,
  });

  /// Crea un evento en Google Calendar
  Future<GoogleCalendarEvent?> createGoogleCalendarEvent({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
  });

  /// Configura el token OAuth2 de Google Calendar
  Future<void> configureGoogleCalendarToken(String token);

  /// Exporta una nota a Notion
  Future<NotionResource?> exportNoteToNotion({
    required String title,
    required String content,
    String? parentPageId,
  });

  /// Exporta una tarea a Notion
  Future<NotionResource?> exportTaskToNotion({
    required String title,
    bool isCompleted = false,
    DateTime? dueDate,
    String? parentPageId,
  });

  /// Configura las credenciales de Notion
  Future<void> configureNotionCredentials({
    required String apiToken,
    String? defaultParentId,
  });

  /// Servicios directos para consultas avanzadas
  GoogleCalendarService get googleCalendarService;
  NotionIntegrationService get notionService;
}
