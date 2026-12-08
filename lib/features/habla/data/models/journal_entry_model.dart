import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/journal_entry.dart';

class JournalEntryModel extends JournalEntry {
  const JournalEntryModel({
    required super.id,
    required super.userId,
    required super.date,
    super.mood,
    super.felt,
    super.affected,
    super.understood,
    super.nextSteps,
    super.sessionId,
  });

  factory JournalEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime date = DateTime.now();
    if (data['date'] is Timestamp) {
      date = (data['date'] as Timestamp).toDate();
    } else if (data['date'] is String) {
      date = DateTime.tryParse(data['date']) ?? DateTime.now();
    }

    return JournalEntryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      date: date,
      mood: data['mood'] ?? '😐',
      felt: data['felt'] ?? '',
      affected: data['affected'] ?? '',
      understood: data['understood'] ?? '',
      nextSteps: data['nextSteps'] ?? '',
      sessionId: data['sessionId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'mood': mood,
      'felt': felt,
      'affected': affected,
      'understood': understood,
      'nextSteps': nextSteps,
      'sessionId': sessionId,
    };
  }

  factory JournalEntryModel.fromEntity(JournalEntry j) {
    return JournalEntryModel(
      id: j.id,
      userId: j.userId,
      date: j.date,
      mood: j.mood,
      felt: j.felt,
      affected: j.affected,
      understood: j.understood,
      nextSteps: j.nextSteps,
      sessionId: j.sessionId,
    );
  }
}
