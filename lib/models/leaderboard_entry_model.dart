import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardEntryModel {
  final String uid;
  final String name;
  final String? photoUrl;
  final int totalFocusMinutes;
  final int xp;
  final int level;
  final DateTime updatedAt;

  const LeaderboardEntryModel({
    required this.uid,
    required this.name,
    this.photoUrl,
    this.totalFocusMinutes = 0,
    this.xp = 0,
    this.level = 1,
    required this.updatedAt,
  });

  factory LeaderboardEntryModel.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntryModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      totalFocusMinutes: map['totalFocusMinutes'] as int? ?? 0,
      xp: map['xp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'photoUrl': photoUrl,
      'totalFocusMinutes': totalFocusMinutes,
      'xp': xp,
      'level': level,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
