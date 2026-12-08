import '../entities/reminder.dart';

abstract class ReminderRepository {
  Stream<List<Reminder>> getReminders();
  Future<List<Reminder>> getRemindersOnce();
  Future<void> addReminder(String title, String description, DateTime dateTime);
  Future<void> updateReminder(Reminder reminder);
  Future<void> deleteReminder(String id);
}
