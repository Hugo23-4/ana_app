class Reminder {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;

  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
  });

  Reminder copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
