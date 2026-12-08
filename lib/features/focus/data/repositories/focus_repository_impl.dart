import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/focus_session.dart';
import '../../domain/entities/focus_stats.dart';
import '../../domain/repositories/focus_repository.dart';
import '../models/focus_session_model.dart';

class FocusRepositoryImpl implements FocusRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth? _auth;
  final String? _customUserId;

  FocusRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    String? userId,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth,
        _customUserId = userId;

  String get _currentUserId {
    if (_customUserId != null && _customUserId.isNotEmpty) return _customUserId;
    final uid = _auth?.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) return uid;
    try {
      final fUid = FirebaseAuth.instance.currentUser?.uid;
      return (fUid != null && fUid.isNotEmpty) ? fUid : 'guest_user';
    } catch (_) {
      return 'guest_user';
    }
  }

  CollectionReference get _focusCollection => _firestore.collection('focus_sessions');

  @override
  Stream<List<FocusSession>> getFocusSessions() {
    if (_currentUserId.isEmpty) {
      return Stream.value([]);
    }

    return _focusCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FocusSessionModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    });
  }

  @override
  Future<void> saveFocusSession(FocusSession session) async {
    if (_currentUserId.isEmpty) return;

    final docRef = session.id.isNotEmpty
        ? _focusCollection.doc(session.id)
        : _focusCollection.doc();

    final model = FocusSessionModel(
      id: docRef.id,
      userId: _currentUserId,
      taskTitle: session.taskTitle,
      taskId: session.taskId,
      durationMinutes: session.durationMinutes,
      completedAt: session.completedAt,
      pointsEarned: session.pointsEarned,
      type: session.type,
    );

    await docRef.set(model.toFirestore());
  }

  @override
  Stream<FocusStats> getFocusStats() {
    return getFocusSessions().map((sessions) {
      final focusOnly = sessions.where((s) => s.type == 'focus').toList();
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      int totalMinutes = 0;
      int totalPoints = 0;
      int todayMinutes = 0;

      final sessionDays = <DateTime>{};

      for (final s in focusOnly) {
        totalMinutes += s.durationMinutes;
        totalPoints += s.pointsEarned;
        if (s.completedAt.isAfter(todayStart) && s.completedAt.isBefore(todayEnd)) {
          todayMinutes += s.durationMinutes;
        }
        sessionDays.add(DateTime(s.completedAt.year, s.completedAt.month, s.completedAt.day));
      }

      // Cálculo de racha consecutiva en días
      int streak = 0;
      DateTime checkDate = todayStart;
      if (!sessionDays.contains(checkDate)) {
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      while (sessionDays.contains(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }

      return FocusStats(
        totalFocusMinutes: totalMinutes,
        totalSessions: focusOnly.length,
        totalPoints: totalPoints,
        todayFocusMinutes: todayMinutes,
        currentStreakDays: streak,
      );
    });
  }
}
