import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/talk_session.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/habla_repository.dart';
import '../models/talk_session_model.dart';
import '../models/journal_entry_model.dart';
import '../services/journal_cipher.dart';

class HablaRepositoryImpl implements HablaRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final JournalCipher _journalCipher;

  HablaRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    JournalCipher? journalCipher,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _journalCipher = journalCipher ?? JournalCipher();

  String get _currentUserId {
    final uid = _auth.currentUser?.uid;
    return (uid != null && uid.isNotEmpty) ? uid : 'guest_user';
  }

  CollectionReference get _sessionsCollection => _firestore.collection('habla_sessions');
  CollectionReference get _journalCollection => _firestore.collection('habla_journal');

  @override
  Stream<List<TalkSession>> getTalkSessions() {
    if (_currentUserId.isEmpty) {
      return Stream.value([]);
    }

    return _sessionsCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TalkSessionModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    });
  }

  @override
  Future<void> saveTalkSession(TalkSession session) async {
    if (_currentUserId.isEmpty) return;

    final docRef = session.id.isNotEmpty
        ? _sessionsCollection.doc(session.id)
        : _sessionsCollection.doc();

    final model = TalkSessionModel(
      id: docRef.id,
      userId: _currentUserId,
      startedAt: session.startedAt,
      endedAt: session.endedAt,
      moodCheckIn: session.moodCheckIn,
      mode: session.mode,
      messages: session.messages,
      summary: session.summary,
      observations: session.observations,
    );

    try {
      await docRef.set(model.toFirestore()).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Future<void> deleteTalkSession(String sessionId) async {
    if (_currentUserId.isEmpty || sessionId.isEmpty) return;
    try {
      await _sessionsCollection.doc(sessionId).delete().timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Stream<List<JournalEntry>> getJournalEntries() {
    if (_currentUserId.isEmpty) {
      return Stream.value([]);
    }

    final source = _journalCollection
        .where('userId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map<JournalEntry>((doc) => JournalEntryModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
    return _decrypted(source);
  }

  /// Re-emits the entries whenever the data or the vault lock state changes.
  Stream<List<JournalEntry>> _decrypted(Stream<List<JournalEntry>> source) {
    late StreamController<List<JournalEntry>> controller;
    StreamSubscription<List<JournalEntry>>? subscription;
    List<JournalEntry>? latest;
    var version = 0;

    Future<void> emit() async {
      final entries = latest;
      if (entries == null) return;
      final current = ++version;
      final opened = await Future.wait(entries.map(_journalCipher.open));
      if (current == version && !controller.isClosed) controller.add(opened);
    }

    controller = StreamController<List<JournalEntry>>(
      onListen: () {
        _journalCipher.vault.addListener(emit);
        subscription = source.listen((entries) {
          latest = entries;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        _journalCipher.vault.removeListener(emit);
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> saveJournalEntry(JournalEntry entry) async {
    if (_currentUserId.isEmpty) return;

    final docRef = entry.id.isNotEmpty
        ? _journalCollection.doc(entry.id)
        : _journalCollection.doc();

    final sealed = await _journalCipher.seal(entry);
    final model = JournalEntryModel.fromEntity(
      sealed.copyWith(id: docRef.id, userId: _currentUserId),
    );

    try {
      await docRef.set(model.toFirestore()).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Future<void> deleteJournalEntry(String entryId) async {
    if (_currentUserId.isEmpty || entryId.isEmpty) return;
    await _journalCollection.doc(entryId).delete();
  }

  @override
  Future<void> clearAllTalkSessions() async {
    if (_currentUserId.isEmpty) return;
    final snap = await _sessionsCollection.where('userId', isEqualTo: _currentUserId).get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Future<void> clearAllJournalEntries() async {
    if (_currentUserId.isEmpty) return;
    final snap = await _journalCollection.where('userId', isEqualTo: _currentUserId).get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}

