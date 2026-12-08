import '../entities/integration_account.dart';
import '../repositories/integrations_repository.dart';

class GetIntegrationsUseCase {
  final IntegrationsRepository repository;

  GetIntegrationsUseCase(this.repository);

  Stream<List<IntegrationAccount>> call() {
    return repository.getIntegrations();
  }
}
