import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityLogModel {
  final String activityId;
  final String type; // 'focus', 'distraction', 'break'
  final int durationMinutes;
  final String? appName;
  final DateTime timestamp;
  final String? category;

  const ActivityLogModel({
    required this.activityId,
    required this.type,
    required this.durationMinutes,
    this.appName,
    required this.timestamp,
    this.category,
  });

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      activityId: map['activityId'] as String? ?? '',
      type: map['type'] as String? ?? 'focus',
      durationMinutes: map['durationMinutes'] as int? ?? 0,
      appName: map['appName'] as String?,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      category: map['category'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'activityId': activityId,
      'type': type,
      'durationMinutes': durationMinutes,
      'appName': appName,
      'timestamp': Timestamp.fromDate(timestamp),
      'category': category,
    };
  }

  ActivityLogModel copyWith({
    String? activityId,
    String? type,
    int? durationMinutes,
    String? appName,
    DateTime? timestamp,
    String? category,
  }) {
    return ActivityLogModel(
      activityId: activityId ?? this.activityId,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      appName: appName ?? this.appName,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
    );
  }
}
