import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/focus_session_model.dart';

class FocusRepository {
  final FirebaseService _firebase = FirebaseService.instance;
  final Uuid _uuid = const Uuid();

  // Create a new focus session
  Future<FocusSessionModel> createSession({
    required String uid,
    required String title,
    required int focusDuration,
    required int shortBreakDuration,
    required int longBreakDuration,
    required bool strictMode,
    required String sound,
  }) async {
    final sessionId = _uuid.v4();
    final now = DateTime.now();
    final session = FocusSessionModel(
      sessionId: sessionId,
      title: title,
      focusDuration: focusDuration,
      shortBreakDuration: shortBreakDuration,
      longBreakDuration: longBreakDuration,
      strictMode: strictMode,
      sound: sound,
      startedAt: now,
      createdAt: now,
    );
    await _firebase
        .focusSessionsCollection(uid)
        .doc(sessionId)
        .set(session.toMap());
    return session;
  }

  // Complete a session
  Future<void> completeSession({
    required String uid,
    required String sessionId,
    required int xpEarned,
  }) async {
    await _firebase.focusSessionsCollection(uid).doc(sessionId).update({
      'completed': true,
      'endedAt': Timestamp.fromDate(DateTime.now()),
      'xpEarned': xpEarned,
    });
  }

  // Cancel (delete) a session
  Future<void> cancelSession({
    required String uid,
    required String sessionId,
  }) async {
    await _firebase.focusSessionsCollection(uid).doc(sessionId).update({
      'completed': false,
      'endedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // Get sessions stream
  Stream<List<FocusSessionModel>> sessionsStream(String uid) {
    return _firebase
        .focusSessionsCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FocusSessionModel.fromMap(doc.data()))
            .toList());
  }

  // Get recent sessions
  Future<List<FocusSessionModel>> getRecentSessions(String uid, {int limit = 5}) async {
    final snapshot = await _firebase
        .focusSessionsCollection(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => FocusSessionModel.fromMap(doc.data()))
        .toList();
  }

  // Get paginated sessions
  Future<Map<String, dynamic>> getPaginatedSessions(String uid, DocumentSnapshot? startAfter, {int limit = 20}) async {
    var query = _firebase
        .focusSessionsCollection(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit);
        
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    
    final snapshot = await query.get();
    final sessions = snapshot.docs.map((doc) => FocusSessionModel.fromMap(doc.data())).toList();
    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    
    return {
      'sessions': sessions,
      'lastDoc': lastDoc,
    };
  }

  // Get sessions for a date range
  Future<List<FocusSessionModel>> getSessionsInRange(
    String uid,
    DateTime start,
    DateTime end,
  ) async {
    final snapshot = await _firebase
        .focusSessionsCollection(uid)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => FocusSessionModel.fromMap(doc.data()))
        .toList();
  }

  // Get today's sessions
  Future<List<FocusSessionModel>> getTodaySessions(String uid) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return getSessionsInRange(uid, startOfDay, endOfDay);
  }

  // Get today's total focus minutes
  Future<int> getTodayFocusMinutes(String uid) async {
    final sessions = await getTodaySessions(uid);
    return sessions
        .where((s) => s.completed)
        .fold<int>(0, (total, s) => total + s.focusDuration);
  }
}
