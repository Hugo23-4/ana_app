import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../models/reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final FirebaseFirestore? _customDb;
  final FirebaseAuth? _customAuth;

  ReminderRepositoryImpl({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _customDb = firestore,
        _customAuth = auth;

  FirebaseFirestore get _db => _customDb ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest_user';

  CollectionReference<Map<String, dynamic>> get _remindersRef =>
      _db.collection('reminders');

  int _toSafeNotificationId(String id) {
    return id.hashCode.abs() % 2147483647;
  }

  @override
  Stream<List<Reminder>> getReminders() {
    if (_userId.isEmpty) return Stream.value([]);
    return _remindersRef
        .where('userId', isEqualTo: _userId)
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReminderModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<List<Reminder>> getRemindersOnce() async {
    if (_userId.isEmpty) return [];
    final snapshot = await _remindersRef
        .where('userId', isEqualTo: _userId)
        .orderBy('dateTime')
        .get();
    return snapshot.docs
        .map((doc) => ReminderModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<void> addReminder(
      String title, String description, DateTime dateTime) async {
    if (_userId.isEmpty) return;
    final docRef = await _remindersRef.add({
      'userId': _userId,
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
    });

    try {
      final notifId = _toSafeNotificationId(docRef.id);
      if (dateTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleNotification(
          id: notifId,
          title: title,
          body: description,
          scheduledTime: dateTime,
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> updateReminder(Reminder reminder) async {
    await _remindersRef.doc(reminder.id).update({
      'title': reminder.title,
      'description': reminder.description,
      'dateTime': Timestamp.fromDate(reminder.dateTime),
    });

    try {
      final notifId = _toSafeNotificationId(reminder.id);
      await NotificationService.cancelNotification(notifId);
      if (reminder.dateTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleNotification(
          id: notifId,
          title: reminder.title,
          body: reminder.description,
          scheduledTime: reminder.dateTime,
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> deleteReminder(String id) async {
    await _remindersRef.doc(id).delete();
    try {
      await NotificationService.cancelNotification(_toSafeNotificationId(id));
    } catch (_) {}
  }
}
