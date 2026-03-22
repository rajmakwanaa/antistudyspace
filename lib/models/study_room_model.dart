import 'package:cloud_firestore/cloud_firestore.dart';

class StudyRoomModel {
  final String roomId;
  final String name;
  final String description;
  final String hostUid;
  final bool isPrivate;
  final String? password;
  final String joinCode;
  final int maxMembers;
  final List<String> memberIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyRoomModel({
    required this.roomId,
    required this.name,
    this.description = '',
    required this.hostUid,
    this.isPrivate = false,
    this.password,
    required this.joinCode,
    this.maxMembers = 20,
    this.memberIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory StudyRoomModel.fromMap(Map<String, dynamic> map) {
    return StudyRoomModel(
      roomId: map['roomId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      hostUid: map['hostUid'] as String? ?? '',
      isPrivate: map['isPrivate'] as bool? ?? false,
      password: map['password'] as String?,
      joinCode: map['joinCode'] as String? ?? '',
      maxMembers: map['maxMembers'] as int? ?? 20,
      memberIds: List<String>.from(map['memberIds'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'name': name,
      'description': description,
      'hostUid': hostUid,
      'isPrivate': isPrivate,
      'password': password,
      'joinCode': joinCode,
      'maxMembers': maxMembers,
      'memberIds': memberIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  StudyRoomModel copyWith({
    String? roomId,
    String? name,
    String? description,
    String? hostUid,
    bool? isPrivate,
    String? password,
    String? joinCode,
    int? maxMembers,
    List<String>? memberIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudyRoomModel(
      roomId: roomId ?? this.roomId,
      name: name ?? this.name,
      description: description ?? this.description,
      hostUid: hostUid ?? this.hostUid,
      isPrivate: isPrivate ?? this.isPrivate,
      password: password ?? this.password,
      joinCode: joinCode ?? this.joinCode,
      maxMembers: maxMembers ?? this.maxMembers,
      memberIds: memberIds ?? this.memberIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isFull => memberIds.length >= maxMembers;
  int get memberCount => memberIds.length;
}

class RoomMessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;

  const RoomMessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
  });

  factory RoomMessageModel.fromMap(Map<String, dynamic> map) {
    return RoomMessageModel(
      messageId: map['messageId'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
