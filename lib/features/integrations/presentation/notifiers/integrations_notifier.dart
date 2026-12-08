import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/integration_account.dart';
import '../../domain/entities/weather_info.dart';
import '../../domain/entities/news_item.dart';
import '../../domain/repositories/integrations_repository.dart';
import '../../domain/usecases/get_integrations_usecase.dart';
import '../../domain/usecases/toggle_integration_usecase.dart';
import '../../domain/usecases/get_weather_context_usecase.dart';
import '../../domain/usecases/get_news_briefing_usecase.dart';
import '../../data/services/google_calendar_service.dart';
import '../../data/services/notion_integration_service.dart';

class IntegrationsNotifier extends ChangeNotifier {
  final IntegrationsRepository _repository;
  final GetIntegrationsUseCase _getIntegrationsUseCase;
  final ToggleIntegrationUseCase _toggleIntegrationUseCase;
  final GetWeatherContextUseCase _getWeatherContextUseCase;
  final GetNewsBriefingUseCase _getNewsBriefingUseCase;

  List<IntegrationAccount> _integrations = [];
  WeatherInfo? _weather;
  List<NewsItem> _news = [];
  bool _isLoading = true;

  // Estados de conectores reales
  List<GoogleCalendarEvent> _googleEvents = [];
  bool _isSyncingGoogle = false;
  bool _isExportingNotion = false;

  StreamSubscription? _integrationsSub;

  List<IntegrationAccount> get integrations => List.unmodifiable(_integrations);
  WeatherInfo? get weather => _weather;
  List<NewsItem> get news => List.unmodifiable(_news);
  bool get isLoading => _isLoading;
  List<GoogleCalendarEvent> get googleEvents => List.unmodifiable(_googleEvents);
  bool get isSyncingGoogle => _isSyncingGoogle;
  bool get isExportingNotion => _isExportingNotion;

  bool get isWeatherEnabled =>
      _integrations.any((i) => i.type == IntegrationType.weather && i.isConnected);

  bool get isNewsEnabled =>
      _integrations.any((i) => i.type == IntegrationType.news && i.isConnected);

  bool get isGoogleCalendarEnabled =>
      _integrations.any((i) => i.type == IntegrationType.googleCalendar && i.isConnected);

  bool get isNotionEnabled =>
      _integrations.any((i) => i.type == IntegrationType.notion && i.isConnected);

  IntegrationsNotifier({
    required IntegrationsRepository repository,
    GetIntegrationsUseCase? getIntegrationsUseCase,
    ToggleIntegrationUseCase? toggleIntegrationUseCase,
    GetWeatherContextUseCase? getWeatherContextUseCase,
    GetNewsBriefingUseCase? getNewsBriefingUseCase,
  })  : _repository = repository,
        _getIntegrationsUseCase = getIntegrationsUseCase ?? GetIntegrationsUseCase(repository),
        _toggleIntegrationUseCase = toggleIntegrationUseCase ?? ToggleIntegrationUseCase(repository),
        _getWeatherContextUseCase = getWeatherContextUseCase ?? GetWeatherContextUseCase(repository),
        _getNewsBriefingUseCase = getNewsBriefingUseCase ?? GetNewsBriefingUseCase(repository) {
    _init();
  }

  void _init() {
    _integrationsSub?.cancel();
    _integrationsSub = _getIntegrationsUseCase().listen((list) {
      _integrations = List<IntegrationAccount>.from(list);
      _isLoading = false;
      notifyListeners();

      // Actualizar datos contextuales si están activos
      if (isWeatherEnabled && _weather == null) {
        refreshWeather();
      }
      if (isNewsEnabled && _news.isEmpty) {
        refreshNews();
      }
      if (isGoogleCalendarEnabled && _googleEvents.isEmpty) {
        syncGoogleCalendar();
      }
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> toggleIntegration(String integrationId, bool isConnected) async {
    final idx = _integrations.indexWhere((i) => i.id == integrationId);
    if (idx >= 0) {
      final updatedList = List<IntegrationAccount>.from(_integrations);
      updatedList[idx] = updatedList[idx].copyWith(isConnected: isConnected);
      _integrations = updatedList;
      notifyListeners();
    }

    await _toggleIntegrationUseCase(integrationId, isConnected);

    if (integrationId == 'int_weather' && isConnected) {
      await refreshWeather();
    } else if (integrationId == 'int_news' && isConnected) {
      await refreshNews();
    } else if (integrationId == 'int_google_cal' && isConnected) {
      await syncGoogleCalendar();
    }
  }

  Future<void> refreshWeather({String? city}) async {
    try {
      _weather = await _getWeatherContextUseCase(city: city);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refreshNews() async {
    try {
      _news = await _getNewsBriefingUseCase();
      notifyListeners();
    } catch (_) {}
  }

  // ─── GOOGLE CALENDAR (§24) ────────────────────────────────────────────────

  Future<bool> isGoogleCalendarConfigured() {
    return _repository.googleCalendarService.isConfigured();
  }

  Future<void> configureGoogleCalendarToken(String token) async {
    await _repository.configureGoogleCalendarToken(token);
    await syncGoogleCalendar();
  }

  Future<void> syncGoogleCalendar() async {
    _isSyncingGoogle = true;
    notifyListeners();
    try {
      final now = DateTime.now();
      final timeMin = DateTime(now.year, now.month, now.day);
      final timeMax = timeMin.add(const Duration(days: 30));
      _googleEvents = await _repository.fetchGoogleCalendarEvents(
        timeMin: timeMin,
        timeMax: timeMax,
      );
    } catch (e) {
      debugPrint('IntegrationsNotifier: error sync Google Calendar: $e');
    } finally {
      _isSyncingGoogle = false;
      notifyListeners();
    }
  }

  Future<GoogleCalendarEvent?> createGoogleEvent({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
  }) async {
    final event = await _repository.createGoogleCalendarEvent(
      title: title,
      startTime: startTime,
      endTime: endTime,
      description: description,
      location: location,
    );
    if (event != null) {
      _googleEvents = [event, ..._googleEvents];
      notifyListeners();
    }
    return event;
  }

  // ─── NOTION (§24) ────────────────────────────────────────────────────────

  Future<bool> isNotionConfigured() {
    return _repository.notionService.isConfigured();
  }

  Future<void> configureNotion({
    required String apiToken,
    String? defaultParentId,
  }) async {
    await _repository.configureNotionCredentials(
      apiToken: apiToken,
      defaultParentId: defaultParentId,
    );
    notifyListeners();
  }

  Future<List<NotionResource>> listNotionDatabases() {
    return _repository.notionService.listDatabases();
  }

  Future<NotionResource?> exportNoteToNotion({
    required String title,
    required String content,
    String? parentPageId,
  }) async {
    _isExportingNotion = true;
    notifyListeners();
    try {
      return await _repository.exportNoteToNotion(
        title: title,
        content: content,
        parentPageId: parentPageId,
      );
    } finally {
      _isExportingNotion = false;
      notifyListeners();
    }
  }

  Future<NotionResource?> exportTaskToNotion({
    required String title,
    bool isCompleted = false,
    DateTime? dueDate,
    String? parentPageId,
  }) async {
    _isExportingNotion = true;
    notifyListeners();
    try {
      return await _repository.exportTaskToNotion(
        title: title,
        isCompleted: isCompleted,
        dueDate: dueDate,
        parentPageId: parentPageId,
      );
    } finally {
      _isExportingNotion = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _integrationsSub?.cancel();
    super.dispose();
  }
}
