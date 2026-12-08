import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/focus_session.dart';

class FocusSessionModel extends FocusSession {
  const FocusSessionModel({
    required super.id,
    required super.userId,
    required super.taskTitle,
    super.taskId,
    required super.durationMinutes,
    required super.completedAt,
    super.pointsEarned,
    super.type,
  });

  factory FocusSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime completed = DateTime.now();
    if (data['completedAt'] is Timestamp) {
      completed = (data['completedAt'] as Timestamp).toDate();
    } else if (data['completedAt'] is String) {
      completed = DateTime.tryParse(data['completedAt']) ?? DateTime.now();
    }

    return FocusSessionModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      taskTitle: data['taskTitle'] ?? '',
      taskId: data['taskId'],
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 25,
      completedAt: completed,
      pointsEarned: (data['pointsEarned'] as num?)?.toInt() ?? 25,
      type: data['type'] ?? 'focus',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'taskTitle': taskTitle,
      'taskId': taskId,
      'durationMinutes': durationMinutes,
      'completedAt': Timestamp.fromDate(completedAt),
      'pointsEarned': pointsEarned,
      'type': type,
    };
  }

  factory FocusSessionModel.fromEntity(FocusSession s) {
    return FocusSessionModel(
      id: s.id,
      userId: s.userId,
      taskTitle: s.taskTitle,
      taskId: s.taskId,
      durationMinutes: s.durationMinutes,
      completedAt: s.completedAt,
      pointsEarned: s.pointsEarned,
      type: s.type,
    );
  }
}
