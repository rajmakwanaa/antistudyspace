import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../focus/providers/focus_provider.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/helpers.dart';

/// Provides daily focus minutes for the past 7 days (for weekly bar chart)
final weeklyDailyFocusProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return [];
  
  final repo = ref.read(focusRepositoryProvider);
  final now = DateTime.now();
  final results = <Map<String, dynamic>>[];
  
  for (int i = 6; i >= 0; i--) {
    final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
    final dayEnd = Helpers.endOfDay(day);
    final sessions = await repo.getSessionsInRange(uid, day, dayEnd);
    final focusMinutes = sessions
        .where((s) => s.completed)
        .fold<int>(0, (sum, s) => sum + s.focusDuration);
    results.add({
      'day': day,
      'minutes': focusMinutes,
    });
  }
  
  return results;
});

/// Provides daily focus minutes for the past 30 days (for monthly line chart)
final monthlyDailyFocusProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return [];
  
  final repo = ref.read(focusRepositoryProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
  final end = Helpers.endOfDay(now);
  
  // Fetch all sessions in range at once (more efficient than 30 queries)
  final allSessions = await repo.getSessionsInRange(uid, start, end);
  
  final results = <Map<String, dynamic>>[];
  for (int i = 29; i >= 0; i--) {
    final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
    final focusMinutes = allSessions
        .where((s) => s.completed && Helpers.isSameDay(s.createdAt, day))
        .fold<int>(0, (sum, s) => sum + s.focusDuration);
    results.add({
      'day': day,
      'minutes': focusMinutes,
    });
  }
  
  return results;
});
