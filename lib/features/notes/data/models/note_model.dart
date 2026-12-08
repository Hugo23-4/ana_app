import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/note.dart';

class NoteModel extends Note {
  const NoteModel({
    required super.id,
    required super.content,
    required super.createdAt,
    super.imageUrl,
    super.type = 'text',
  });

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return NoteModel(
      id: doc.id,
      content: data['content'] ?? '',
      createdAt: _parseDate(data['createdAt']),
      imageUrl: data['imageUrl'] as String?,
      type: data['type'] as String? ?? 'text',
    );
  }

  factory NoteModel.fromEntity(Note note) {
    return NoteModel(
      id: note.id,
      content: note.content,
      createdAt: note.createdAt,
      imageUrl: note.imageUrl,
      type: note.type,
    );
  }

  Map<String, dynamic> toMap(String userId) {
    return {
      'userId': userId,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'imageUrl': imageUrl,
      'type': type,
    };
  }
}
