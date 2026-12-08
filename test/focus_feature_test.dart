import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/focus/domain/entities/focus_session.dart';
import 'package:ana_app/features/focus/domain/entities/focus_stats.dart';
import 'package:ana_app/features/focus/domain/repositories/focus_repository.dart';
import 'package:ana_app/features/focus/domain/usecases/get_focus_sessions_usecase.dart';
import 'package:ana_app/features/focus/domain/usecases/save_focus_session_usecase.dart';
import 'package:ana_app/features/focus/domain/usecases/get_focus_stats_usecase.dart';
import 'package:ana_app/features/focus/presentation/notifiers/focus_notifier.dart';

class MockFocusRepository implements FocusRepository {
  final List<FocusSession> sessions = [];

  @override
  Stream<List<FocusSession>> getFocusSessions() {
    return Stream.value(sessions);
  }

  @override
  Future<void> saveFocusSession(FocusSession session) async {
    sessions.add(session);
  }

  @override
  Stream<FocusStats> getFocusStats() {
    int totalMin = 0;
    int totalPts = 0;
    for (final s in sessions) {
      totalMin += s.durationMinutes;
      totalPts += s.pointsEarned;
    }
    return Stream.value(FocusStats(
      totalFocusMinutes: totalMin,
      totalSessions: sessions.length,
      totalPoints: totalPts,
      todayFocusMinutes: totalMin,
      currentStreakDays: sessions.isNotEmpty ? 1 : 0,
    ));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Focus Entities Tests', () {
    test('FocusSession entity holds duration, points, and task information', () {
      final session = FocusSession(
        id: 's_1',
        userId: 'u_1',
        taskTitle: 'Estudiar Flutter',
        durationMinutes: 25,
        completedAt: DateTime(2026, 9, 30, 14, 0),
        pointsEarned: 25,
      );

      expect(session.taskTitle, equals('Estudiar Flutter'));
      expect(session.durationMinutes, equals(25));
      expect(session.pointsEarned, equals(25));
      expect(session.type, equals('focus'));

      final copy = session.copyWith(durationMinutes: 50, pointsEarned: 50);
      expect(copy.durationMinutes, equals(50));
      expect(copy.pointsEarned, equals(50));
    });

    test('FocusStats entity computes stats correctly', () {
      const stats = FocusStats(
        totalFocusMinutes: 120,
        totalSessions: 4,
        totalPoints: 120,
        todayFocusMinutes: 50,
        currentStreakDays: 3,
      );

      expect(stats.totalFocusMinutes, equals(120));
      expect(stats.totalSessions, equals(4));
      expect(stats.currentStreakDays, equals(3));
    });
  });

  group('FocusNotifier Tests', () {
    late MockFocusRepository mockRepo;
    late FocusNotifier notifier;

    setUp(() {
      mockRepo = MockFocusRepository();
      notifier = FocusNotifier(
        getFocusSessionsUseCase: GetFocusSessionsUseCase(mockRepo),
        saveFocusSessionUseCase: SaveFocusSessionUseCase(mockRepo),
        getFocusStatsUseCase: GetFocusStatsUseCase(mockRepo),
        enableTts: false,
      );
    });

    tearDown(() {
      notifier.dispose();
    });

    test('Initial state is idle with 25 minutes default', () {
      expect(notifier.status, equals(FocusTimerStatus.idle));
      expect(notifier.mode, equals(FocusModeType.focus));
      expect(notifier.remainingSeconds, equals(25 * 60));
      expect(notifier.formattedTime, equals('25:00'));
      expect(notifier.progressRatio, equals(0.0));
    });

    test('startSession changes status to running and updates task', () {
      notifier.startSession(taskTitle: 'Terminar informe', minutes: 25);

      expect(notifier.status, equals(FocusTimerStatus.running));
      expect(notifier.currentTaskTitle, equals('Terminar informe'));
      expect(notifier.remainingSeconds, equals(25 * 60));
    });

    test('pause and resume toggle status appropriately', () {
      notifier.startSession(minutes: 25);
      expect(notifier.status, equals(FocusTimerStatus.running));

      notifier.pause();
      expect(notifier.status, equals(FocusTimerStatus.paused));

      notifier.resume();
      expect(notifier.status, equals(FocusTimerStatus.running));

      notifier.stop();
      expect(notifier.status, equals(FocusTimerStatus.idle));
    });

    test('reset updates duration and mode', () {
      notifier.reset(minutes: 5, mode: FocusModeType.shortBreak);

      expect(notifier.status, equals(FocusTimerStatus.idle));
      expect(notifier.mode, equals(FocusModeType.shortBreak));
      expect(notifier.remainingSeconds, equals(5 * 60));
      expect(notifier.formattedTime, equals('05:00'));
    });
  });
}
