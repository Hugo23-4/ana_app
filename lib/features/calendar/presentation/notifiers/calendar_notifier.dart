import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/event.dart';
import '../../domain/usecases/get_events_usecase.dart';
import '../../domain/usecases/add_event_usecase.dart';
import '../../domain/usecases/update_event_usecase.dart';
import '../../domain/usecases/delete_event_usecase.dart';

class CalendarNotifier extends ChangeNotifier {
  final GetEventsUseCase getEventsUseCase;
  final AddEventUseCase addEventUseCase;
  final UpdateEventUseCase updateEventUseCase;
  final DeleteEventUseCase deleteEventUseCase;

  List<Event> _events = [];
  Map<DateTime, List<Event>> _eventsMap = {};
  bool _isLoading = true;
  StreamSubscription<List<Event>>? _subscription;

  List<Event> get events => _events;
  Map<DateTime, List<Event>> get eventsMap => _eventsMap;
  bool get isLoading => _isLoading;

  CalendarNotifier({
    required this.getEventsUseCase,
    required this.addEventUseCase,
    required this.updateEventUseCase,
    required this.deleteEventUseCase,
  }) {
    _init();
  }

  void _init() {
    _subscription = getEventsUseCase().listen((eventList) {
      _events = eventList;
      final Map<DateTime, List<Event>> map = {};
      for (final event in eventList) {
        final key =
            DateTime.utc(event.date.year, event.date.month, event.date.day);
        map.putIfAbsent(key, () => []).add(event);
      }
      _eventsMap = map;
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  List<Event> getEventsForDay(DateTime day) {
    final key = DateTime.utc(day.year, day.month, day.day);
    return _eventsMap[key] ?? [];
  }

  Future<void> addEvent(String title, String description, DateTime date) async {
    await addEventUseCase(title, description, date);
  }

  Future<void> updateEvent(Event event) async {
    await updateEventUseCase(event);
  }

  Future<void> deleteEvent(String id) async {
    await deleteEventUseCase(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
