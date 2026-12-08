import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/weather_info.dart';

/// Servicio de previsión meteorológica contextual (§22 del Roadmap).
/// Utiliza la API abierta y sin clave Open-Meteo para consultas reales,
/// con fallback local determinista y sin rastreo en caso de estar offline.
class WeatherIntegrationService {
  final http.Client? _client;

  WeatherIntegrationService({http.Client? client}) : _client = client;

  http.Client get _httpClient => _client ?? http.Client();

  // Coordenadas pre-calculadas de ciudades comunes para velocidad instantánea
  static const Map<String, (double, double)> _presetCoordinates = {
    'madrid': (40.4168, -3.7038),
    'barcelona': (41.3879, 2.1699),
    'valencia': (39.4699, -0.3763),
    'sevilla': (37.3891, -5.9845),
    'zaragoza': (41.6488, -0.8891),
    'málaga': (36.7213, -4.4214),
    'malaga': (36.7213, -4.4214),
    'bilbao': (43.2630, -2.9350),
    'buenos aires': (-34.6037, -58.3816),
    'ciudad de méxico': (19.4326, -99.1332),
    'cdmx': (19.4326, -99.1332),
    'bogotá': (4.7110, -74.0721),
    'bogota': (4.7110, -74.0721),
  };

  /// Obtiene la previsión meteorológica contextual respetando la privacidad del usuario (§22).
  Future<WeatherInfo> fetchCurrentWeather({String? city}) async {
    final effectiveCity = city?.trim().isNotEmpty == true ? city!.trim() : 'Madrid';
    final now = DateTime.now();

    try {
      double? lat;
      double? lon;

      final normalized = effectiveCity.toLowerCase();
      if (_presetCoordinates.containsKey(normalized)) {
        final coords = _presetCoordinates[normalized]!;
        lat = coords.$1;
        lon = coords.$2;
      } else {
        // Geocodificación abierta con Open-Meteo
        final geoUrl = Uri.parse(
          'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(effectiveCity)}&count=1&language=es&format=json',
        );
        final geoRes = await _httpClient.get(geoUrl).timeout(const Duration(milliseconds: 2500));
        if (geoRes.statusCode == 200) {
          final geoData = jsonDecode(geoRes.body);
          if (geoData is Map && geoData['results'] is List && (geoData['results'] as List).isNotEmpty) {
            final first = (geoData['results'] as List).first;
            lat = (first['latitude'] as num?)?.toDouble();
            lon = (first['longitude'] as num?)?.toDouble();
          }
        }
      }

      if (lat != null && lon != null) {
        final weatherUrl = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,precipitation,weather_code&hourly=precipitation_probability&forecast_days=1',
        );
        final weatherRes = await _httpClient.get(weatherUrl).timeout(const Duration(milliseconds: 2500));
        if (weatherRes.statusCode == 200) {
          final wData = jsonDecode(weatherRes.body);
          final current = wData['current'] as Map<String, dynamic>?;
          final hourly = wData['hourly'] as Map<String, dynamic>?;

          if (current != null) {
            final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 20.0;
            final code = (current['weather_code'] as num?)?.toInt() ?? 0;

            int maxProb = 0;
            if (hourly != null && hourly['precipitation_probability'] is List) {
              final probs = (hourly['precipitation_probability'] as List)
                  .whereType<num>()
                  .map((n) => n.toInt());
              if (probs.isNotEmpty) {
                maxProb = probs.reduce((a, b) => a > b ? a : b);
              }
            }

            final parsed = _mapWmoCode(code, now.hour);
            String? advisory;
            if (maxProb >= 50) {
              advisory = 'Alta probabilidad de precipitaciones ($maxProb%). Lleva paraguas.';
            } else if (maxProb >= 30) {
              advisory = 'Probabilidad moderada de lluvia ($maxProb%) en desplazamientos al aire libre.';
            }

            return WeatherInfo(
              city: effectiveCity,
              temperatureCelsius: temp,
              condition: parsed.condition,
              iconEmoji: parsed.emoji,
              precipitationChance: maxProb,
              advisoryMessage: advisory,
              updatedAt: now,
            );
          }
        }
      }
    } catch (_) {
      // En caso de estar sin conexión o fallo de red, se activa el fallback local determinista
    }

    return _fallbackLocalWeather(effectiveCity, now);
  }

  ({String condition, String emoji}) _mapWmoCode(int code, int currentHour) {
    final isNight = currentHour >= 21 || currentHour < 7;

    switch (code) {
      case 0:
        return isNight
            ? (condition: 'Noche despejada', emoji: '🌙')
            : (condition: 'Soleado', emoji: '☀️');
      case 1:
      case 2:
      case 3:
        return (condition: 'Parcialmente nublado', emoji: '⛅');
      case 45:
      case 48:
        return (condition: 'Niebla', emoji: '🌫️');
      case 51:
      case 53:
      case 55:
        return (condition: 'Llovizna', emoji: '🌦️');
      case 61:
      case 63:
      case 65:
        return (condition: 'Lluvia', emoji: '🌧️');
      case 71:
      case 73:
      case 75:
      case 77:
        return (condition: 'Nieve', emoji: '❄️');
      case 80:
      case 81:
      case 82:
        return (condition: 'Chubascos', emoji: '🌧️');
      case 95:
      case 96:
      case 99:
        return (condition: 'Tormenta', emoji: '⛈️');
      default:
        return (condition: 'Variable', emoji: '🌤️');
    }
  }

  WeatherInfo _fallbackLocalWeather(String city, DateTime now) {
    double temp = 21.0;
    String condition = 'Soleado';
    String emoji = '☀️';
    int rainChance = 10;
    String? advisory;

    if (now.month >= 10 || now.month <= 3) {
      temp = 14.5;
      condition = 'Parcialmente nublado';
      emoji = '⛅';
      rainChance = 35;
    }

    if (now.hour >= 20 || now.hour < 7) {
      emoji = '🌙';
      condition = 'Noche despejada';
      temp -= 4.0;
    }

    if (rainChance >= 30) {
      advisory = 'Probabilidad moderada de precipitaciones en desplazamientos al aire libre.';
    }

    return WeatherInfo(
      city: city,
      temperatureCelsius: temp,
      condition: condition,
      iconEmoji: emoji,
      precipitationChance: rainChance,
      advisoryMessage: advisory,
      updatedAt: now,
    );
  }
}
