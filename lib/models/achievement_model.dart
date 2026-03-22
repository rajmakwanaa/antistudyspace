import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementModel {
  final String achievementId;
  final String title;
  final String description;
  final String icon;
  final int xpReward;
  final String ruleType;
  final int ruleValue;
  final bool unlocked;
  final DateTime? unlockedAt;

  const AchievementModel({
    required this.achievementId,
    required this.title,
    required this.description,
    required this.icon,
    this.xpReward = 0,
    required this.ruleType,
    required this.ruleValue,
    this.unlocked = false,
    this.unlockedAt,
  });

  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      achievementId: map['achievementId'] as String? ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      icon: map['icon'] as String? ?? '🏆',
      xpReward: map['xpReward'] as int? ?? 0,
      ruleType: map['ruleType'] as String? ?? '',
      ruleValue: map['ruleValue'] as int? ?? 0,
      unlocked: map['unlocked'] as bool? ?? false,
      unlockedAt: (map['unlockedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'achievementId': achievementId,
      'title': title,
      'description': description,
      'icon': icon,
      'xpReward': xpReward,
      'ruleType': ruleType,
      'ruleValue': ruleValue,
      'unlocked': unlocked,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
    };
  }

  AchievementModel copyWith({
    String? achievementId,
    String? title,
    String? description,
    String? icon,
    int? xpReward,
    String? ruleType,
    int? ruleValue,
    bool? unlocked,
    DateTime? unlockedAt,
  }) {
    return AchievementModel(
      achievementId: achievementId ?? this.achievementId,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      xpReward: xpReward ?? this.xpReward,
      ruleType: ruleType ?? this.ruleType,
      ruleValue: ruleValue ?? this.ruleValue,
      unlocked: unlocked ?? this.unlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}
