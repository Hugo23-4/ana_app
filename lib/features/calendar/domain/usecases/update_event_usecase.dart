import '../entities/event.dart';
import '../repositories/event_repository.dart';

class UpdateEventUseCase {
  final EventRepository repository;

  UpdateEventUseCase(this.repository);

  Future<void> call(Event event) {
    return repository.updateEvent(event);
  }
}
