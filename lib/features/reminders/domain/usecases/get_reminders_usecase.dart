import '../entities/reminder.dart';
import '../repositories/reminder_repository.dart';

class GetRemindersUseCase {
  final ReminderRepository repository;

  GetRemindersUseCase(this.repository);

  Stream<List<Reminder>> call() {
    return repository.getReminders();
  }
}
