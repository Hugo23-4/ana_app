class Project {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String iconEmoji;
  final String colorHex;
  final List<String> taskIds;
  final List<String> noteIds;
  final List<String> eventIds;
  final List<String> shoppingItemIds;
  final List<String> financeEntryIds;
  final DateTime createdAt;
  final bool isArchived;
  final String status; // 'active', 'completed', 'paused'

  const Project({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    this.iconEmoji = '📁',
    this.colorHex = '#3F51B5', // Indigo default
    this.taskIds = const [],
    this.noteIds = const [],
    this.eventIds = const [],
    this.shoppingItemIds = const [],
    this.financeEntryIds = const [],
    required this.createdAt,
    this.isArchived = false,
    this.status = 'active',
  });

  Project copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? iconEmoji,
    String? colorHex,
    List<String>? taskIds,
    List<String>? noteIds,
    List<String>? eventIds,
    List<String>? shoppingItemIds,
    List<String>? financeEntryIds,
    DateTime? createdAt,
    bool? isArchived,
    String? status,
  }) {
    return Project(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      colorHex: colorHex ?? this.colorHex,
      taskIds: taskIds ?? this.taskIds,
      noteIds: noteIds ?? this.noteIds,
      eventIds: eventIds ?? this.eventIds,
      shoppingItemIds: shoppingItemIds ?? this.shoppingItemIds,
      financeEntryIds: financeEntryIds ?? this.financeEntryIds,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
      status: status ?? this.status,
    );
  }
}
