import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/talk_session.dart';
import '../../domain/entities/talk_message.dart';
import '../../domain/entities/talk_summary.dart';
import '../../domain/entities/emotional_observation.dart';

class TalkSessionModel extends TalkSession {
  const TalkSessionModel({
    required super.id,
    required super.userId,
    required super.startedAt,
    super.endedAt,
    super.moodCheckIn,
    super.mode,
    super.messages,
    super.summary,
    super.observations,
  });

  factory TalkSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime startedAt = DateTime.now();
    if (data['startedAt'] is Timestamp) {
      startedAt = (data['startedAt'] as Timestamp).toDate();
    } else if (data['startedAt'] is String) {
      startedAt = DateTime.tryParse(data['startedAt']) ?? DateTime.now();
    }

    DateTime? endedAt;
    if (data['endedAt'] is Timestamp) {
      endedAt = (data['endedAt'] as Timestamp).toDate();
    } else if (data['endedAt'] is String) {
      endedAt = DateTime.tryParse(data['endedAt']);
    }

    final rawMessages = data['messages'] as List<dynamic>? ?? [];
    final messages = rawMessages.map((m) {
      final map = m as Map<String, dynamic>;
      DateTime msgTime = DateTime.now();
      if (map['timestamp'] is Timestamp) {
        msgTime = (map['timestamp'] as Timestamp).toDate();
      } else if (map['timestamp'] is String) {
        msgTime = DateTime.tryParse(map['timestamp']) ?? DateTime.now();
      }

      return TalkMessage(
        id: map['id'] ?? '',
        sender: map['sender'] ?? 'user',
        text: map['text'] ?? '',
        timestamp: msgTime,
        isEmergencyAlert: map['isEmergencyAlert'] ?? false,
      );
    }).toList();

    final rawObs = data['observations'] as List<dynamic>? ?? [];
    final observations = rawObs.map((o) {
      final map = o as Map<String, dynamic>;
      return EmotionalObservation(
        descriptor: map['descriptor'] ?? '',
        snippet: map['snippet'] ?? '',
        intensity: map['intensity'] ?? 'moderada',
      );
    }).toList();

    TalkSummary? summary;
    if (data['summary'] is Map<String, dynamic>) {
      final sumMap = data['summary'] as Map<String, dynamic>;
      summary = TalkSummary(
        whatHappened: sumMap['whatHappened'] ?? '',
        howUserFeels: sumMap['howUserFeels'] ?? '',
        mainConcern: sumMap['mainConcern'] ?? '',
        whatInControl: sumMap['whatInControl'] ?? '',
        whatOutOfControl: sumMap['whatOutOfControl'] ?? '',
        pendingItems: List<String>.from(sumMap['pendingItems'] ?? []),
        reflectionQuestion: sumMap['reflectionQuestion'] ?? '',
      );
    }

    return TalkSessionModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      startedAt: startedAt,
      endedAt: endedAt,
      moodCheckIn: data['moodCheckIn'],
      mode: data['mode'] ?? 'desahogo',
      messages: messages,
      summary: summary,
      observations: observations,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'startedAt': Timestamp.fromDate(startedAt),
      if (endedAt != null) 'endedAt': Timestamp.fromDate(endedAt!),
      'moodCheckIn': moodCheckIn,
      'mode': mode,
      'messages': messages.map((m) => {
        'id': m.id,
        'sender': m.sender,
        'text': m.text,
        'timestamp': Timestamp.fromDate(m.timestamp),
        'isEmergencyAlert': m.isEmergencyAlert,
      }).toList(),
      'observations': observations.map((o) => {
        'descriptor': o.descriptor,
        'snippet': o.snippet,
        'intensity': o.intensity,
      }).toList(),
      if (summary != null)
        'summary': {
          'whatHappened': summary!.whatHappened,
          'howUserFeels': summary!.howUserFeels,
          'mainConcern': summary!.mainConcern,
          'whatInControl': summary!.whatInControl,
          'whatOutOfControl': summary!.whatOutOfControl,
          'pendingItems': summary!.pendingItems,
          'reflectionQuestion': summary!.reflectionQuestion,
        },
    };
  }

  factory TalkSessionModel.fromEntity(TalkSession s) {
    return TalkSessionModel(
      id: s.id,
      userId: s.userId,
      startedAt: s.startedAt,
      endedAt: s.endedAt,
      moodCheckIn: s.moodCheckIn,
      mode: s.mode,
      messages: s.messages,
      summary: s.summary,
      observations: s.observations,
    );
  }
}
