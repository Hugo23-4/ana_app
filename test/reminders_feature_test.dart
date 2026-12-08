import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/reminders/domain/entities/reminder.dart';
import 'package:ana_app/features/reminders/data/models/reminder_model.dart';
import 'package:ana_app/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:ana_app/features/reminders/domain/usecases/get_reminders_usecase.dart';
import 'package:ana_app/features/reminders/domain/usecases/add_reminder_usecase.dart';
import 'package:ana_app/features/reminders/domain/usecases/update_reminder_usecase.dart';
import 'package:ana_app/features/reminders/domain/usecases/delete_reminder_usecase.dart';
import 'package:ana_app/features/reminders/presentation/notifiers/reminders_notifier.dart';

class MockReminderRepository implements ReminderRepository {
  final _controller = StreamController<List<Reminder>>.broadcast();
  final List<Reminder> _inMemory = [];

  @override
  Stream<List<Reminder>> getReminders() => _controller.stream;

  @override
  Future<List<Reminder>> getRemindersOnce() async => List.unmodifiable(_inMemory);

  @override
  Future<void> addReminder(String title, String description, DateTime dateTime) async {
    final item = Reminder(
      id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      dateTime: dateTime,
    );
    _inMemory.add(item);
    _controller.add(List.unmodifiable(_inMemory));
  }

  @override
  Future<void> updateReminder(Reminder reminder) async {
    final idx = _inMemory.indexWhere((r) => r.id == reminder.id);
    if (idx != -1) {
      _inMemory[idx] = reminder;
      _controller.add(List.unmodifiable(_inMemory));
    }
  }

  @override
  Future<void> deleteReminder(String id) async {
    _inMemory.removeWhere((r) => r.id == id);
    _controller.add(List.unmodifiable(_inMemory));
  }

  void emit(List<Reminder> items) {
    _inMemory
      ..clear()
      ..addAll(items);
    _controller.add(List.unmodifiable(_inMemory));
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('Reminders Feature Tests (Entities, Models, & Safe Notifications)', () {
    test('Reminder entity creates, copies and compares correctly', () {
      final now = DateTime.now();
      final reminder = Reminder(
        id: 'rem_1',
        title: 'Comprar billete de tren',
        description: 'Vía web',
        dateTime: now,
      );

      expect(reminder.id, 'rem_1');
      expect(reminder.title, 'Comprar billete de tren');
      expect(reminder.description, 'Vía web');

      final updated = reminder.copyWith(title: 'Comprar billete de avión');
      expect(updated.title, 'Comprar billete de avión');
      expect(updated.description, 'Vía web');
      expect(updated.id, 'rem_1');
    });

    test('ReminderModel converts to map accurately with userId', () {
      final now = DateTime.now();
      final model = ReminderModel(
        id: 'rem_2',
        title: 'Cita con el dentista',
        description: 'Revisión anual',
        dateTime: now,
      );

      final map = model.toMap('user_abc_123');
      expect(map['userId'], 'user_abc_123');
      expect(map['title'], 'Cita con el dentista');
      expect(map['description'], 'Revisión anual');
      expect(map['dateTime'], isNotNull);
    });

    test('Safe notification ID generates 31-bit positive integers for all strings', () {
      final testStrings = [
        'rem_1',
        'document_abc_def_999999',
        'very_long_firebase_firestore_document_identifier_123456789',
        'xyz',
        '-negative-hash-string-test-case',
      ];

      for (final str in testStrings) {
        final notifId = str.hashCode.abs() % 2147483647;
        expect(notifId, greaterThanOrEqualTo(0));
        expect(notifId, lessThan(2147483647));
      }
    });

    test('RemindersNotifier updates state reactively upon stream emissions', () async {
      final mockRepo = MockReminderRepository();
      final notifier = RemindersNotifier(
        getRemindersUseCase: GetRemindersUseCase(mockRepo),
        addReminderUseCase: AddReminderUseCase(mockRepo),
        updateReminderUseCase: UpdateReminderUseCase(mockRepo),
        deleteReminderUseCase: DeleteReminderUseCase(mockRepo),
      );

      expect(notifier.reminders, isEmpty);

      final item = Reminder(
        id: 'rem_3',
        title: 'Reunión semanal',
        description: 'En Meet',
        dateTime: DateTime.now().add(const Duration(hours: 2)),
      );

      mockRepo.emit([item]);
      await Future.delayed(const Duration(milliseconds: 10));

      expect(notifier.reminders.length, 1);
      expect(notifier.reminders.first.title, 'Reunión semanal');
      expect(notifier.isLoading, isFalse);

      notifier.dispose();
      mockRepo.dispose();
    });

    test('ReminderModel.fromMap parses ISO string, DateTime, and handles null safely', () {
      final now = DateTime(2026, 10, 1, 14, 0);

      // ISO string
      final fromIso = ReminderModel.fromMap('rem_iso', {
        'title': 'Dentista',
        'description': 'Limpieza',
        'dateTime': now.toIso8601String(),
      });
      expect(fromIso.dateTime.year, 2026);
      expect(fromIso.title, 'Dentista');

      // Native DateTime
      final fromDt = ReminderModel.fromMap('rem_dt', {
        'title': 'Comprar pan',
        'dateTime': now,
      });
      expect(fromDt.dateTime, now);

      // Missing / null date fallback
      final fromNull = ReminderModel.fromMap('rem_null', {
        'title': 'Sin fecha previa',
      });
      expect(fromNull.dateTime, isNotNull);
    });
  });
}
