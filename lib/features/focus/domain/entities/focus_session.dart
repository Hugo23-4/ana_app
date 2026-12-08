class FocusSession {
  final String id;
  final String userId;
  final String taskTitle;
  final String? taskId;
  final int durationMinutes;
  final DateTime completedAt;
  final int pointsEarned;
  final String type; // 'focus' o 'break'

  const FocusSession({
    required this.id,
    required this.userId,
    required this.taskTitle,
    this.taskId,
    required this.durationMinutes,
    required this.completedAt,
    this.pointsEarned = 25,
    this.type = 'focus',
  });

  FocusSession copyWith({
    String? id,
    String? userId,
    String? taskTitle,
    String? taskId,
    int? durationMinutes,
    DateTime? completedAt,
    int? pointsEarned,
    String? type,
  }) {
    return FocusSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      taskTitle: taskTitle ?? this.taskTitle,
      taskId: taskId ?? this.taskId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      completedAt: completedAt ?? this.completedAt,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      type: type ?? this.type,
    );
  }
}
