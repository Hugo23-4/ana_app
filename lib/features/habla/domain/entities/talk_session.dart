import 'talk_message.dart';
import 'emotional_observation.dart';
import 'talk_summary.dart';

class TalkSession {
  final String id;
  final String userId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? moodCheckIn; // 😄, 🙂, 😐, 😕, 😞, 😣
  final String mode; // 'desahogo', 'ordenar', 'reflexionar', 'accion'
  final List<TalkMessage> messages;
  final TalkSummary? summary;
  final List<EmotionalObservation> observations;

  const TalkSession({
    required this.id,
    required this.userId,
    required this.startedAt,
    this.endedAt,
    this.moodCheckIn,
    this.mode = 'desahogo',
    this.messages = const [],
    this.summary,
    this.observations = const [],
  });

  TalkSession copyWith({
    String? id,
    String? userId,
    DateTime? startedAt,
    DateTime? endedAt,
    String? moodCheckIn,
    String? mode,
    List<TalkMessage>? messages,
    TalkSummary? summary,
    List<EmotionalObservation>? observations,
  }) {
    return TalkSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      moodCheckIn: moodCheckIn ?? this.moodCheckIn,
      mode: mode ?? this.mode,
      messages: messages ?? this.messages,
      summary: summary ?? this.summary,
      observations: observations ?? this.observations,
    );
  }
}
