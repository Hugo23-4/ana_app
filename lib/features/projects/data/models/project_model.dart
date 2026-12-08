import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/project.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    super.iconEmoji,
    super.colorHex,
    super.taskIds,
    super.noteIds,
    super.eventIds,
    super.shoppingItemIds,
    super.financeEntryIds,
    required super.createdAt,
    super.isArchived,
    super.status,
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime createdDate = DateTime.now();
    if (data['createdAt'] is Timestamp) {
      createdDate = (data['createdAt'] as Timestamp).toDate();
    } else if (data['createdAt'] is String) {
      createdDate = DateTime.tryParse(data['createdAt']) ?? DateTime.now();
    }

    return ProjectModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      iconEmoji: data['iconEmoji'] ?? '📁',
      colorHex: data['colorHex'] ?? '#3F51B5',
      taskIds: List<String>.from(data['taskIds'] ?? []),
      noteIds: List<String>.from(data['noteIds'] ?? []),
      eventIds: List<String>.from(data['eventIds'] ?? []),
      shoppingItemIds: List<String>.from(data['shoppingItemIds'] ?? []),
      financeEntryIds: List<String>.from(data['financeEntryIds'] ?? []),
      createdAt: createdDate,
      isArchived: data['isArchived'] ?? false,
      status: data['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'iconEmoji': iconEmoji,
      'colorHex': colorHex,
      'taskIds': taskIds,
      'noteIds': noteIds,
      'eventIds': eventIds,
      'shoppingItemIds': shoppingItemIds,
      'financeEntryIds': financeEntryIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'isArchived': isArchived,
      'status': status,
    };
  }

  factory ProjectModel.fromEntity(Project p) {
    return ProjectModel(
      id: p.id,
      userId: p.userId,
      title: p.title,
      description: p.description,
      iconEmoji: p.iconEmoji,
      colorHex: p.colorHex,
      taskIds: p.taskIds,
      noteIds: p.noteIds,
      eventIds: p.eventIds,
      shoppingItemIds: p.shoppingItemIds,
      financeEntryIds: p.financeEntryIds,
      createdAt: p.createdAt,
      isArchived: p.isArchived,
      status: p.status,
    );
  }
}
