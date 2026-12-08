import '../entities/event.dart';

abstract class EventRepository {
  Stream<List<Event>> getEvents();
  Future<List<Event>> getEventsOnce();
  Future<void> addEvent(String title, String description, DateTime date);
  Future<void> updateEvent(Event event);
  Future<void> deleteEvent(String id);
}
