import '../entities/news_item.dart';
import '../repositories/integrations_repository.dart';

class GetNewsBriefingUseCase {
  final IntegrationsRepository repository;

  GetNewsBriefingUseCase(this.repository);

  Future<List<NewsItem>> call({int limit = 8}) {
    return repository.getNewsBriefing(limit: limit);
  }
}
