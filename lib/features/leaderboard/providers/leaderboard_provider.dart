import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/leaderboard_entry_model.dart';
import '../repositories/leaderboard_repository.dart';

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) {
  return LeaderboardRepository();
});

final weeklyLeaderboardProvider = StreamProvider<List<LeaderboardEntryModel>>((ref) {
  return ref.read(leaderboardRepositoryProvider).weeklyLeaderboardStream();
});
