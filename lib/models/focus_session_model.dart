import 'package:cloud_firestore/cloud_firestore.dart';

class FocusSessionModel {
  final String sessionId;
  final String title;
  final int focusDuration;
  final int shortBreakDuration;
  final int longBreakDuration;
  final bool strictMode;
  final String sound;
  final bool completed;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int xpEarned;
  final DateTime createdAt;

  const FocusSessionModel({
    required this.sessionId,
    this.title = 'Focus Session',
    required this.focusDuration,
    this.shortBreakDuration = 5,
    this.longBreakDuration = 15,
    this.strictMode = false,
    this.sound = 'none',
    this.completed = false,
    this.startedAt,
    this.endedAt,
    this.xpEarned = 0,
    required this.createdAt,
  });

  factory FocusSessionModel.fromMap(Map<String, dynamic> map) {
    return FocusSessionModel(
      sessionId: map['sessionId'] as String? ?? '',
      title: map['title'] as String? ?? 'Focus Session',
      focusDuration: map['focusDuration'] as int? ?? 25,
      shortBreakDuration: map['shortBreakDuration'] as int? ?? 5,
      longBreakDuration: map['longBreakDuration'] as int? ?? 15,
      strictMode: map['strictMode'] as bool? ?? false,
      sound: map['sound'] as String? ?? 'none',
      completed: map['completed'] as bool? ?? false,
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      endedAt: (map['endedAt'] as Timestamp?)?.toDate(),
      xpEarned: map['xpEarned'] as int? ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'title': title,
      'focusDuration': focusDuration,
      'shortBreakDuration': shortBreakDuration,
      'longBreakDuration': longBreakDuration,
      'strictMode': strictMode,
      'sound': sound,
      'completed': completed,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      'xpEarned': xpEarned,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  FocusSessionModel copyWith({
    String? sessionId,
    String? title,
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    bool? strictMode,
    String? sound,
    bool? completed,
    DateTime? startedAt,
    DateTime? endedAt,
    int? xpEarned,
    DateTime? createdAt,
  }) {
    return FocusSessionModel(
      sessionId: sessionId ?? this.sessionId,
      title: title ?? this.title,
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      strictMode: strictMode ?? this.strictMode,
      sound: sound ?? this.sound,
      completed: completed ?? this.completed,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      xpEarned: xpEarned ?? this.xpEarned,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  int get actualFocusMinutes {
    if (startedAt == null || endedAt == null) return 0;
    return endedAt!.difference(startedAt!).inMinutes;
  }
}
