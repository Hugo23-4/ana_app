import '../entities/weather_info.dart';
import '../repositories/integrations_repository.dart';

class GetWeatherContextUseCase {
  final IntegrationsRepository repository;

  GetWeatherContextUseCase(this.repository);

  Future<WeatherInfo?> call({String? city}) {
    return repository.getWeatherContext(city: city);
  }
}
