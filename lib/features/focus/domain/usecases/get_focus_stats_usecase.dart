import '../entities/focus_stats.dart';
import '../repositories/focus_repository.dart';

class GetFocusStatsUseCase {
  final FocusRepository repository;

  GetFocusStatsUseCase(this.repository);

  Stream<FocusStats> call() {
    return repository.getFocusStats();
  }
}
