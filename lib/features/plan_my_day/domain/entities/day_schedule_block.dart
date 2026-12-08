class DayScheduleBlock {
  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final String type; // 'task', 'event', 'break', 'focus'
  final bool isBreak;
  final bool isFixedEvent;
  final String? relatedTaskId;
  final String? relatedEventId;

  const DayScheduleBlock({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.isBreak = false,
    this.isFixedEvent = false,
    this.relatedTaskId,
    this.relatedEventId,
  });

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  String get timeFormatted {
    final startH = startTime.hour.toString().padLeft(2, '0');
    final startM = startTime.minute.toString().padLeft(2, '0');
    final endH = endTime.hour.toString().padLeft(2, '0');
    final endM = endTime.minute.toString().padLeft(2, '0');
    return '$startH:$startM - $endH:$endM';
  }

  DayScheduleBlock copyWith({
    String? id,
    String? title,
    DateTime? startTime,
    DateTime? endTime,
    String? type,
    bool? isBreak,
    bool? isFixedEvent,
    String? relatedTaskId,
    String? relatedEventId,
  }) {
    return DayScheduleBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      isBreak: isBreak ?? this.isBreak,
      isFixedEvent: isFixedEvent ?? this.isFixedEvent,
      relatedTaskId: relatedTaskId ?? this.relatedTaskId,
      relatedEventId: relatedEventId ?? this.relatedEventId,
    );
  }
}
