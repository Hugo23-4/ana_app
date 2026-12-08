class FocusStats {
  final int totalFocusMinutes;
  final int totalSessions;
  final int totalPoints;
  final int todayFocusMinutes;
  final int currentStreakDays;

  const FocusStats({
    this.totalFocusMinutes = 0,
    this.totalSessions = 0,
    this.totalPoints = 0,
    this.todayFocusMinutes = 0,
    this.currentStreakDays = 0,
  });

  FocusStats copyWith({
    int? totalFocusMinutes,
    int? totalSessions,
    int? totalPoints,
    int? todayFocusMinutes,
    int? currentStreakDays,
  }) {
    return FocusStats(
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      totalSessions: totalSessions ?? this.totalSessions,
      totalPoints: totalPoints ?? this.totalPoints,
      todayFocusMinutes: todayFocusMinutes ?? this.todayFocusMinutes,
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
    );
  }
}
