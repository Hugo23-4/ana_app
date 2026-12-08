import 'package:ana_app/features/assistant/domain/entities/action_proposal.dart';

class TalkSummary {
  final String whatHappened;
  final String howUserFeels;
  final String mainConcern;
  final String whatInControl;
  final String whatOutOfControl;
  final List<String> pendingItems;
  final List<ActionProposal> practicalActions;
  final String reflectionQuestion;

  const TalkSummary({
    this.whatHappened = '',
    this.howUserFeels = '',
    this.mainConcern = '',
    this.whatInControl = '',
    this.whatOutOfControl = '',
    this.pendingItems = const [],
    this.practicalActions = const [],
    this.reflectionQuestion = '',
  });

  TalkSummary copyWith({
    String? whatHappened,
    String? howUserFeels,
    String? mainConcern,
    String? whatInControl,
    String? whatOutOfControl,
    List<String>? pendingItems,
    List<ActionProposal>? practicalActions,
    String? reflectionQuestion,
  }) {
    return TalkSummary(
      whatHappened: whatHappened ?? this.whatHappened,
      howUserFeels: howUserFeels ?? this.howUserFeels,
      mainConcern: mainConcern ?? this.mainConcern,
      whatInControl: whatInControl ?? this.whatInControl,
      whatOutOfControl: whatOutOfControl ?? this.whatOutOfControl,
      pendingItems: pendingItems ?? this.pendingItems,
      practicalActions: practicalActions ?? this.practicalActions,
      reflectionQuestion: reflectionQuestion ?? this.reflectionQuestion,
    );
  }
}
