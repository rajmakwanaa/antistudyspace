import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/study_room_model.dart';
import '../repositories/room_repository.dart';

final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  return RoomRepository();
});

final publicRoomsProvider = StreamProvider<List<StudyRoomModel>>((ref) {
  return ref.read(roomRepositoryProvider).publicRoomsStream();
});

final myRoomsProvider = StreamProvider<List<StudyRoomModel>>((ref) {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return Stream.value([]);
  return ref.read(roomRepositoryProvider).myRoomsStream(uid);
});

final roomDetailProvider = StreamProvider.family<StudyRoomModel?, String>((ref, roomId) {
  return ref.read(roomRepositoryProvider).roomStream(roomId);
});

final roomMessagesProvider = StreamProvider.family<List<RoomMessageModel>, String>((ref, roomId) {
  return ref.read(roomRepositoryProvider).messagesStream(roomId);
});
