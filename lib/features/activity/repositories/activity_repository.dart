import 'package:uuid/uuid.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/activity_log_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityRepository {
  final FirebaseService _firebase = FirebaseService.instance;
  final Uuid _uuid = const Uuid();

  Future<void> logActivity({
    required String uid,
    required String type,
    required int durationMinutes,
    String? appName,
    String? category,
  }) async {
    final activityId = _uuid.v4();
    final log = ActivityLogModel(
      activityId: activityId,
      type: type,
      durationMinutes: durationMinutes,
      appName: appName,
      timestamp: DateTime.now(),
      category: category,
    );
    await _firebase.activityLogsCollection(uid).doc(activityId).set(log.toMap());
  }

  Stream<List<ActivityLogModel>> activityStream(String uid) {
    return _firebase
        .activityLogsCollection(uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ActivityLogModel.fromMap(doc.data()))
            .toList());
  }

  Future<List<ActivityLogModel>> getActivitiesInRange(
    String uid,
    DateTime start,
    DateTime end,
  ) async {
    final snapshot = await _firebase
        .activityLogsCollection(uid)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('timestamp', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ActivityLogModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<ActivityLogModel>> getTodayActivities(String uid) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return getActivitiesInRange(uid, startOfDay, endOfDay);
  }
}
