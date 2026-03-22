import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/study_room_model.dart';

class RoomRepository {
  final FirebaseService _firebase = FirebaseService.instance;
  final Uuid _uuid = const Uuid();

  Future<StudyRoomModel> createRoom({
    required String hostUid,
    required String name,
    required String description,
    required bool isPrivate,
    String? password,
    int maxMembers = 20,
  }) async {
    final roomId = _uuid.v4();
    final now = DateTime.now();
    final room = StudyRoomModel(
      roomId: roomId,
      name: name,
      description: description,
      hostUid: hostUid,
      isPrivate: isPrivate,
      password: password,
      joinCode: Helpers.generateJoinCode(),
      maxMembers: maxMembers,
      memberIds: [hostUid],
      createdAt: now,
      updatedAt: now,
    );
    await _firebase.studyRoomDoc(roomId).set(room.toMap());
    return room;
  }

  Future<void> updateRoom({
    required String roomId,
    required Map<String, dynamic> data,
  }) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _firebase.studyRoomDoc(roomId).update(data);
  }

  Future<void> deleteRoom(String roomId) async {
    // Delete messages subcollection
    final messages = await _firebase.roomMessagesCollection(roomId).get();
    for (var doc in messages.docs) {
      await doc.reference.delete();
    }
    await _firebase.studyRoomDoc(roomId).delete();
  }

  Future<void> joinRoom({required String roomId, required String uid}) async {
    await _firebase.studyRoomDoc(roomId).update({
      'memberIds': FieldValue.arrayUnion([uid]),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> leaveRoom({required String roomId, required String uid}) async {
    await _firebase.studyRoomDoc(roomId).update({
      'memberIds': FieldValue.arrayRemove([uid]),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Stream<List<StudyRoomModel>> publicRoomsStream() {
    return _firebase.studyRoomsCollection
        .where('isPrivate', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudyRoomModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<StudyRoomModel>> myRoomsStream(String uid) {
    return _firebase.studyRoomsCollection
        .where('memberIds', arrayContains: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudyRoomModel.fromMap(doc.data()))
            .toList());
  }

  Stream<StudyRoomModel?> roomStream(String roomId) {
    return _firebase.studyRoomDoc(roomId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return StudyRoomModel.fromMap(doc.data()!);
    });
  }

  Future<StudyRoomModel?> findRoomByJoinCode(String code) async {
    final snapshot = await _firebase.studyRoomsCollection
        .where('joinCode', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return StudyRoomModel.fromMap(snapshot.docs.first.data());
  }

  // Messages
  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final messageId = _uuid.v4();
    final message = RoomMessageModel(
      messageId: messageId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      createdAt: DateTime.now(),
    );
    await _firebase
        .roomMessagesCollection(roomId)
        .doc(messageId)
        .set(message.toMap());
  }

  Stream<List<RoomMessageModel>> messagesStream(String roomId) {
    return _firebase
        .roomMessagesCollection(roomId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RoomMessageModel.fromMap(doc.data()))
            .toList());
  }
}
