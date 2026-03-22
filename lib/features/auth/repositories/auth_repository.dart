import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/user_model.dart';

class AuthRepository {
  final FirebaseService _firebase = FirebaseService.instance;

  // Email sign up
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return await _firebase.auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Login
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _firebase.auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Google sign-in
  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await _firebase.auth.signInWithCredential(credential);
  }

  // Password reset
  Future<void> resetPassword(String email) async {
    await _firebase.auth.sendPasswordResetEmail(email: email);
  }

  // Sign out
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _firebase.auth.signOut();
  }

  // Phone Auth - send OTP
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) codeSent,
    required void Function(String errorMessage) onError,
    required void Function(PhoneAuthCredential credential) onAutoVerify,
    int? forceResendingToken,
  }) async {
    await _firebase.auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      forceResendingToken: forceResendingToken,
      verificationCompleted: (PhoneAuthCredential credential) {
        onAutoVerify(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(_getPhoneAuthError(e.code));
      },
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId, resendToken);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  // Phone Auth - sign in with auto-verified credential
  Future<UserCredential> signInWithPhoneCredential(PhoneAuthCredential credential) async {
    return await _firebase.auth.signInWithCredential(credential);
  }

  // Phone Auth - verify OTP and sign in
  Future<UserCredential> signInWithOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _firebase.auth.signInWithCredential(credential);
  }

  String _getPhoneAuthError(String code) {
    switch (code) {
      case 'invalid-phone-number':
        return 'Invalid phone number. Use format: +91XXXXXXXXXX';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Try again later.';
      case 'invalid-verification-code':
        return 'Invalid OTP code. Please check and try again.';
      default:
        return 'Phone verification failed. Please try again.';
    }
  }

  // Create user profile in Firestore
  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    String? photoUrl,
  }) async {
    final now = DateTime.now();
    final userModel = UserModel(
      uid: uid,
      name: name,
      email: email,
      photoUrl: photoUrl,
      createdAt: now,
      updatedAt: now,
    );
    await _firebase.userDoc(uid).set(userModel.toMap());
  }

  // Check if user profile exists
  Future<bool> userProfileExists(String uid) async {
    final doc = await _firebase.userDoc(uid).get();
    return doc.exists;
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firebase.userDoc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!);
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _firebase.userDoc(uid).update(data);
  }
}
