import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  FirebaseService._() {
    // Enable offline persistence
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  }
  static final FirebaseService instance = FirebaseService._();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // User references
  CollectionReference<Map<String, dynamic>> get usersCollection =>
      firestore.collection('users');

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      usersCollection.doc(uid);

  CollectionReference<Map<String, dynamic>> focusSessionsCollection(String uid) =>
      userDoc(uid).collection('focusSessions');

  CollectionReference<Map<String, dynamic>> templatesCollection(String uid) =>
      userDoc(uid).collection('templates');

  CollectionReference<Map<String, dynamic>> activityLogsCollection(String uid) =>
      userDoc(uid).collection('activityLogs');

  // Study rooms
  CollectionReference<Map<String, dynamic>> get studyRoomsCollection =>
      firestore.collection('studyRooms');

  DocumentReference<Map<String, dynamic>> studyRoomDoc(String roomId) =>
      studyRoomsCollection.doc(roomId);

  CollectionReference<Map<String, dynamic>> roomMessagesCollection(String roomId) =>
      studyRoomDoc(roomId).collection('messages');

  // Leaderboard
  CollectionReference<Map<String, dynamic>> leaderboardEntriesCollection(String weekKey) =>
      firestore.collection('leaderboardWeekly').doc(weekKey).collection('entries');

  // Achievements
  CollectionReference<Map<String, dynamic>> get achievementsCollection =>
      firestore.collection('achievements');

  // Storage references
  Reference profilePhotoRef(String uid) =>
      storage.ref('profile_photos/$uid.jpg');

  // Current user helper
  String? get currentUid => auth.currentUser?.uid;

  User? get currentUser => auth.currentUser;

  Stream<User?> get authStateChanges => auth.authStateChanges();
}
