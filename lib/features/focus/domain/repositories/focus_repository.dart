import '../entities/focus_session.dart';
import '../entities/focus_stats.dart';

abstract class FocusRepository {
  Stream<List<FocusSession>> getFocusSessions();
  Future<void> saveFocusSession(FocusSession session);
  Stream<FocusStats> getFocusStats();
}
