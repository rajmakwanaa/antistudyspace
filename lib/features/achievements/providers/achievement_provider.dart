import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/achievement_model.dart';

final achievementsProvider = Provider<List<AchievementModel>>((ref) {
  return AppConstants.achievementDefinitions.map((def) {
    return AchievementModel.fromMap(def);
  }).toList();
});
