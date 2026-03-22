import 'package:cloud_firestore/cloud_firestore.dart';

class TemplateModel {
  final String templateId;
  final String name;
  final int focusDuration;
  final int shortBreakDuration;
  final int longBreakDuration;
  final bool strictMode;
  final String sound;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TemplateModel({
    required this.templateId,
    required this.name,
    required this.focusDuration,
    this.shortBreakDuration = 5,
    this.longBreakDuration = 15,
    this.strictMode = false,
    this.sound = 'none',
    required this.createdAt,
    required this.updatedAt,
  });

  factory TemplateModel.fromMap(Map<String, dynamic> map) {
    return TemplateModel(
      templateId: map['templateId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      focusDuration: map['focusDuration'] as int? ?? 25,
      shortBreakDuration: map['shortBreakDuration'] as int? ?? 5,
      longBreakDuration: map['longBreakDuration'] as int? ?? 15,
      strictMode: map['strictMode'] as bool? ?? false,
      sound: map['sound'] as String? ?? 'none',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'templateId': templateId,
      'name': name,
      'focusDuration': focusDuration,
      'shortBreakDuration': shortBreakDuration,
      'longBreakDuration': longBreakDuration,
      'strictMode': strictMode,
      'sound': sound,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TemplateModel copyWith({
    String? templateId,
    String? name,
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    bool? strictMode,
    String? sound,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TemplateModel(
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      strictMode: strictMode ?? this.strictMode,
      sound: sound ?? this.sound,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
