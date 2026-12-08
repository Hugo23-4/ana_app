import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/usecases/get_reminders_usecase.dart';
import '../../domain/usecases/add_reminder_usecase.dart';
import '../../domain/usecases/update_reminder_usecase.dart';
import '../../domain/usecases/delete_reminder_usecase.dart';

class RemindersNotifier extends ChangeNotifier {
  final GetRemindersUseCase getRemindersUseCase;
  final AddReminderUseCase addReminderUseCase;
  final UpdateReminderUseCase updateReminderUseCase;
  final DeleteReminderUseCase deleteReminderUseCase;

  List<Reminder> _reminders = [];
  bool _isLoading = true;
  StreamSubscription<List<Reminder>>? _subscription;
  bool _disposed = false;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;

  RemindersNotifier({
    required this.getRemindersUseCase,
    required this.addReminderUseCase,
    required this.updateReminderUseCase,
    required this.deleteReminderUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getRemindersUseCase().listen((reminderList) {
      if (_disposed) return;
      _reminders = reminderList;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      if (_disposed) return;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addReminder(
      String title, String description, DateTime dateTime) async {
    await addReminderUseCase(title, description, dateTime);
  }

  Future<void> updateReminder(Reminder reminder) async {
    await updateReminderUseCase(reminder);
  }

  Future<void> deleteReminder(String id) async {
    await deleteReminderUseCase(id);
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
