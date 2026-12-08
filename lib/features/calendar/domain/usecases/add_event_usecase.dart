import '../repositories/event_repository.dart';

class AddEventUseCase {
  final EventRepository repository;

  AddEventUseCase(this.repository);

  Future<void> call(String title, String description, DateTime date) {
    return repository.addEvent(title, description, date);
  }
}
