class JournalEntry {
  final String id;
  final String userId;
  final DateTime date;
  final String mood;
  final String felt;
  final String affected;
  final String understood;
  final String nextSteps;
  final String? sessionId;
  /// True when encrypted fields could not be read; such entries are read-only.
  final bool isLocked;

  const JournalEntry({
    required this.id,
    required this.userId,
    required this.date,
    this.mood = '😐',
    this.felt = '',
    this.affected = '',
    this.understood = '',
    this.nextSteps = '',
    this.sessionId,
    this.isLocked = false,
  });

  JournalEntry copyWith({
    String? id,
    String? userId,
    DateTime? date,
    String? mood,
    String? felt,
    String? affected,
    String? understood,
    String? nextSteps,
    String? sessionId,
    bool? isLocked,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      felt: felt ?? this.felt,
      affected: affected ?? this.affected,
      understood: understood ?? this.understood,
      nextSteps: nextSteps ?? this.nextSteps,
      sessionId: sessionId ?? this.sessionId,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}
