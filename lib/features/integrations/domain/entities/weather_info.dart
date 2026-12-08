/// Información meteorológica contextual (§22 del Roadmap).
class WeatherInfo {
  final String city;
  final double temperatureCelsius;
  final String condition;
  final String iconEmoji;
  final int precipitationChance; // 0 - 100%
  final String? advisoryMessage;   // e.g. "Previsión de lluvia para tu reunión de la tarde"
  final DateTime updatedAt;

  const WeatherInfo({
    required this.city,
    required this.temperatureCelsius,
    required this.condition,
    required this.iconEmoji,
    required this.precipitationChance,
    this.advisoryMessage,
    required this.updatedAt,
  });

  bool get hasRainWarning => precipitationChance >= 50;

  String get summary => '$iconEmoji ${temperatureCelsius.round()}°C • $condition';
}
