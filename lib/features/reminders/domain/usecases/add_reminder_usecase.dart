import '../repositories/reminder_repository.dart';

class AddReminderUseCase {
  final ReminderRepository repository;

  AddReminderUseCase(this.repository);

  Future<void> call(String title, String description, DateTime dateTime) {
    return repository.addReminder(title, description, dateTime);
  }
}
