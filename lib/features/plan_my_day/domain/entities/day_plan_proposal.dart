import 'day_schedule_block.dart';

class DayPlanProposal {
  final DateTime date;
  final List<DayScheduleBlock> blocks;
  final String summary;
  final int totalFocusMinutes;
  final int totalBreakMinutes;

  const DayPlanProposal({
    required this.date,
    required this.blocks,
    required this.summary,
    this.totalFocusMinutes = 0,
    this.totalBreakMinutes = 0,
  });

  DayPlanProposal copyWith({
    DateTime? date,
    List<DayScheduleBlock>? blocks,
    String? summary,
    int? totalFocusMinutes,
    int? totalBreakMinutes,
  }) {
    return DayPlanProposal(
      date: date ?? this.date,
      blocks: blocks ?? this.blocks,
      summary: summary ?? this.summary,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      totalBreakMinutes: totalBreakMinutes ?? this.totalBreakMinutes,
    );
  }
}
