import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ana_app/features/integrations/domain/entities/integration_account.dart';
import 'package:ana_app/features/integrations/domain/entities/weather_info.dart';
import 'package:ana_app/features/integrations/domain/entities/news_item.dart';
import 'package:ana_app/features/integrations/domain/repositories/integrations_repository.dart';
import 'package:ana_app/features/integrations/data/repositories/integrations_repository_impl.dart';
import 'package:ana_app/features/integrations/data/services/weather_integration_service.dart';
import 'package:ana_app/features/integrations/data/services/news_integration_service.dart';
import 'package:ana_app/features/integrations/data/services/google_calendar_service.dart';
import 'package:ana_app/features/integrations/data/services/notion_integration_service.dart';
import 'package:ana_app/features/integrations/presentation/notifiers/integrations_notifier.dart';

const _rss = '''<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0"><channel>
<item><title><![CDATA[Titular A &amp; B]]></title><link>https://example.test/a</link>
<description><![CDATA[<p>Resumen con <b>etiqueta</b></p>]]></description>
<pubDate>Tue, 08 Dec 2026 18:10:59 +0100</pubDate></item>
<item><title>Segundo</title></item>
</channel></rss>''';

NewsIntegrationService _fakeNewsService() => NewsIntegrationService(
      client: MockClient((_) async => http.Response(_rss, 200)),
    );

class MockIntegrationsRepository implements IntegrationsRepository {
  final List<IntegrationAccount> _items = List.from(IntegrationsRepositoryImpl.defaultIntegrations);
  final _controller = StreamController<List<IntegrationAccount>>.broadcast();

  final WeatherIntegrationService _weatherService = WeatherIntegrationService();
  final NewsIntegrationService _newsService = _fakeNewsService();
  final GoogleCalendarService _gcalService = GoogleCalendarService();
  final NotionIntegrationService _notionService = NotionIntegrationService();

  @override
  GoogleCalendarService get googleCalendarService => _gcalService;

  @override
  NotionIntegrationService get notionService => _notionService;

  @override
  Stream<List<IntegrationAccount>> getIntegrations() async* {
    yield List.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<void> toggleIntegration(String integrationId, bool isConnected) async {
    final idx = _items.indexWhere((i) => i.id == integrationId);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(
        isConnected: isConnected,
        lastSyncedAt: isConnected ? DateTime.now() : null,
      );
      _controller.add(List.unmodifiable(_items));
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

  @override
  Future<List<GoogleCalendarEvent>> fetchGoogleCalendarEvents({DateTime? timeMin, DateTime? timeMax}) async {
    return [];
  }

  @override
  Future<GoogleCalendarEvent?> createGoogleCalendarEvent({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? location,
  }) async {
    return null;
  }

  @override
  Future<void> configureGoogleCalendarToken(String token) async {}

  @override
  Future<NotionResource?> exportNoteToNotion({
    required String title,
    required String content,
    String? parentPageId,
  }) async {
    return null;
  }

  @override
  Future<NotionResource?> exportTaskToNotion({
    required String title,
    bool isCompleted = false,
    DateTime? dueDate,
    String? parentPageId,
  }) async {
    return null;
  }

  @override
  Future<void> configureNotionCredentials({
    required String apiToken,
    String? defaultParentId,
  }) async {}

  void dispose() {
    _controller.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Integrations & External Services Tests (Sections 21, 22 & 24 of Roadmap)', () {
    test('IntegrationAccount entity and default integrations preserve architecture', () {
      final defaultList = IntegrationsRepositoryImpl.defaultIntegrations;
      expect(defaultList.length, greaterThanOrEqualTo(7));

      expect(defaultList.any((i) => i.type == IntegrationType.googleCalendar), isTrue);
      expect(defaultList.any((i) => i.type == IntegrationType.weather), isTrue);
      expect(defaultList.any((i) => i.type == IntegrationType.news), isTrue);
      expect(defaultList.any((i) => i.type == IntegrationType.notion), isTrue);

      final weatherAccount = defaultList.firstWhere((i) => i.type == IntegrationType.weather);
      expect(weatherAccount.permissions.isNotEmpty, isTrue);
    });

    test('WeatherInfo computes rain alert and summary accurately', () {
      final sunny = WeatherInfo(
        city: 'Valencia',
        temperatureCelsius: 24.0,
        condition: 'Despejado',
        iconEmoji: '☀️',
        precipitationChance: 10,
        updatedAt: DateTime.now(),
      );
      expect(sunny.hasRainWarning, isFalse);
      expect(sunny.summary, contains('24°C'));

      final rainy = WeatherInfo(
        city: 'Bilbao',
        temperatureCelsius: 16.0,
        condition: 'Lluvia moderada',
        iconEmoji: '🌧️',
        precipitationChance: 75,
        advisoryMessage: 'Llevar paraguas',
        updatedAt: DateTime.now(),
      );
      expect(rainy.hasRainWarning, isTrue);
      expect(rainy.advisoryMessage, 'Llevar paraguas');
    });

    test('NewsIntegrationService reads real feeds and supports category filter (§21)', () async {
      final service = _fakeNewsService();

      final all = await service.fetchCuratedBriefing(limit: 4);
      expect(all.map((n) => n.category).toSet().length, 4);

      final market = await service.fetchCuratedBriefing(category: 'Mercados');
      expect(market, hasLength(2));
      expect(market.first.title, 'Titular A & B');
      expect(market.first.summary, 'Resumen con etiqueta');
      expect(market.first.url, 'https://example.test/a');
      expect(market.first.publishedAt.toUtc(), DateTime.utc(2026, 12, 8, 17, 10, 59));
    });

    test('NewsIntegrationService never invents headlines when offline', () async {
      final service = NewsIntegrationService(
        client: MockClient((_) async => http.Response('down', 503)),
      );
      expect(await service.fetchCuratedBriefing(), isEmpty);
    });

    test('WeatherIntegrationService returns realistic contextual info for various cities (§22)', () async {
      final service = WeatherIntegrationService();
      final infoMadrid = await service.fetchCurrentWeather(city: 'Madrid');
      expect(infoMadrid.city, 'Madrid');
      expect(infoMadrid.temperatureCelsius, isPositive);
      expect(infoMadrid.iconEmoji.isNotEmpty, isTrue);

      final infoValencia = await service.fetchCurrentWeather(city: 'Valencia');
      expect(infoValencia.city, 'Valencia');
      expect(infoValencia.precipitationChance, inInclusiveRange(0, 100));
    });

    test('IntegrationsNotifier reactively manages connections, weather, and news', () async {
      final repo = MockIntegrationsRepository();
      final notifier = IntegrationsNotifier(repository: repo);

      // Wait for stream emission
      await Future.delayed(const Duration(milliseconds: 50));
      expect(notifier.integrations.isNotEmpty, isTrue);

      // Toggle weather connection
      await notifier.toggleIntegration('int_weather', true);
      expect(notifier.isWeatherEnabled, isTrue);

      // Refresh weather
      await notifier.refreshWeather(city: 'Barcelona');
      expect(notifier.weather, isNotNull);
      expect(notifier.weather!.city, 'Barcelona');

      // Refresh news
      await notifier.refreshNews();
      expect(notifier.news.length, 8);

      // Disconnect Google Calendar
      await notifier.toggleIntegration('int_google_cal', false);
      final gCal = notifier.integrations.firstWhere((i) => i.id == 'int_google_cal');
      expect(gCal.isConnected, isFalse);

      repo.dispose();
    });
  });
}
