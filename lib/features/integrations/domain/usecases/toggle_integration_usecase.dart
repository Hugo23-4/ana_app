import '../repositories/integrations_repository.dart';

class ToggleIntegrationUseCase {
  final IntegrationsRepository repository;

  ToggleIntegrationUseCase(this.repository);

  Future<void> call(String integrationId, bool isConnected) {
    return repository.toggleIntegration(integrationId, isConnected);
  }
}
