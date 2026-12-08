import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../models/event_model.dart';

class EventRepositoryImpl implements EventRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest_user';

  CollectionReference<Map<String, dynamic>> get _eventsRef =>
      _db.collection('events');

  @override
  Stream<List<Event>> getEvents() {
    if (_userId.isEmpty) return Stream.value([]);
    return _eventsRef
        .where('userId', isEqualTo: _userId)
        .orderBy('date')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  @override
  Future<List<Event>> getEventsOnce() async {
    if (_userId.isEmpty) return [];
    final snapshot = await _eventsRef
        .where('userId', isEqualTo: _userId)
        .orderBy('date')
        .get();
    return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> addEvent(String title, String description, DateTime date) async {
    if (_userId.isEmpty) return;
    final event = EventModel(
      id: '',
      title: title,
      description: description,
      date: date,
      createdAt: DateTime.now(),
    );
    try {
      await _eventsRef.add(event.toMap(_userId)).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Future<void> updateEvent(Event event) async {
    try {
      await _eventsRef.doc(event.id).update({
        'title': event.title,
        'description': event.description,
        'date': Timestamp.fromDate(event.date),
      }).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Future<void> deleteEvent(String id) async {
    try {
      await _eventsRef.doc(id).delete().timeout(const Duration(seconds: 2));
    } catch (_) {}
  }
}
