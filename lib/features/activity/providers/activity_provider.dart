import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/activity_log_model.dart';
import '../../../core/services/firebase_service.dart';
import '../repositories/activity_repository.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository();
});

final activityStreamProvider = StreamProvider<List<ActivityLogModel>>((ref) {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return Stream.value([]);
  return ref.read(activityRepositoryProvider).activityStream(uid);
});
