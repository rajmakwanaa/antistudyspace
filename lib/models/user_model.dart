import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? bio;
  final int dailyGoalMinutes;
  final int totalFocusMinutes;
  final int totalDistractionMinutes;
  final int totalSessions;
  final int completedSessions;
  final int currentStreak;
  final int longestStreak;
  final int xp;
  final int level;
  final bool onboardingCompleted;
  final bool notificationsEnabled;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.bio,
    this.dailyGoalMinutes = 120,
    this.totalFocusMinutes = 0,
    this.totalDistractionMinutes = 0,
    this.totalSessions = 0,
    this.completedSessions = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.xp = 0,
    this.level = 1,
    this.onboardingCompleted = false,
    this.notificationsEnabled = true,
    this.reminderEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      bio: map['bio'] as String?,
      dailyGoalMinutes: map['dailyGoalMinutes'] as int? ?? 120,
      totalFocusMinutes: map['totalFocusMinutes'] as int? ?? 0,
      totalDistractionMinutes: map['totalDistractionMinutes'] as int? ?? 0,
      totalSessions: map['totalSessions'] as int? ?? 0,
      completedSessions: map['completedSessions'] as int? ?? 0,
      currentStreak: map['currentStreak'] as int? ?? 0,
      longestStreak: map['longestStreak'] as int? ?? 0,
      xp: map['xp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      reminderEnabled: map['reminderEnabled'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'dailyGoalMinutes': dailyGoalMinutes,
      'totalFocusMinutes': totalFocusMinutes,
      'totalDistractionMinutes': totalDistractionMinutes,
      'totalSessions': totalSessions,
      'completedSessions': completedSessions,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'xp': xp,
      'level': level,
      'onboardingCompleted': onboardingCompleted,
      'notificationsEnabled': notificationsEnabled,
      'reminderEnabled': reminderEnabled,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    String? bio,
    int? dailyGoalMinutes,
    int? totalFocusMinutes,
    int? totalDistractionMinutes,
    int? totalSessions,
    int? completedSessions,
    int? currentStreak,
    int? longestStreak,
    int? xp,
    int? level,
    bool? onboardingCompleted,
    bool? notificationsEnabled,
    bool? reminderEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      totalDistractionMinutes: totalDistractionMinutes ?? this.totalDistractionMinutes,
      totalSessions: totalSessions ?? this.totalSessions,
      completedSessions: completedSessions ?? this.completedSessions,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
