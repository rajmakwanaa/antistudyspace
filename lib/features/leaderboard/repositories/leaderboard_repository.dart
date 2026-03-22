import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/leaderboard_entry_model.dart';

class LeaderboardRepository {
  final FirebaseService _firebase = FirebaseService.instance;

  Future<void> updateLeaderboardEntry({
    required String uid,
    required String name,
    String? photoUrl,
    required int totalFocusMinutes,
    required int xp,
    required int level,
  }) async {
    final weekKey = Helpers.getWeekKey();
    final entry = LeaderboardEntryModel(
      uid: uid,
      name: name,
      photoUrl: photoUrl,
      totalFocusMinutes: totalFocusMinutes,
      xp: xp,
      level: level,
      updatedAt: DateTime.now(),
    );
    await _firebase.leaderboardEntriesCollection(weekKey).doc(uid).set(
          entry.toMap(),
          SetOptions(merge: true),
        );
  }

  Stream<List<LeaderboardEntryModel>> weeklyLeaderboardStream() {
    final weekKey = Helpers.getWeekKey();
    return _firebase
        .leaderboardEntriesCollection(weekKey)
        .orderBy('xp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LeaderboardEntryModel.fromMap(doc.data()))
            .toList());
  }

  Future<List<LeaderboardEntryModel>> getWeeklyLeaderboard() async {
    final weekKey = Helpers.getWeekKey();
    final snapshot = await _firebase
        .leaderboardEntriesCollection(weekKey)
        .orderBy('xp', descending: true)
        .limit(50)
        .get();
    return snapshot.docs
        .map((doc) => LeaderboardEntryModel.fromMap(doc.data()))
        .toList();
  }
}
