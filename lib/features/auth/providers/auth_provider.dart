import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

// Auth action state
enum AuthStatus { idle, loading, success, error }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({this.status = AuthStatus.idle, this.errorMessage});

  AuthState copyWith({AuthStatus? status, String? errorMessage}) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState());

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state.status == AuthStatus.loading) return; // Prevent double-tap

    state = const AuthState(status: AuthStatus.loading);
    try {
      // Sanitize inputs
      final sanitizedEmail = email.trim().toLowerCase();
      final sanitizedName = name.trim();

      if (sanitizedName.isEmpty) {
        state = const AuthState(
          status: AuthStatus.error,
          errorMessage: 'Please enter your name.',
        );
        return;
      }

      final credential = await _repository
          .signUpWithEmail(
            email: sanitizedEmail,
            password: password,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Connection timed out. Please try again.'),
          );

      if (credential.user != null) {
        await _repository.createUserProfile(
          uid: credential.user!.uid,
          name: sanitizedName,
          email: sanitizedEmail,
          photoUrl: credential.user!.photoURL,
        );
      }
      state = const AuthState(status: AuthStatus.success);
    } on FirebaseAuthException catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _getAuthErrorMessage(e.code),
      );
    } catch (e) {
      debugPrint('⚠️ Auth signUp error: $e');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _sanitizeError(e.toString()),
      );
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (state.status == AuthStatus.loading) return; // Prevent double-tap

    state = const AuthState(status: AuthStatus.loading);
    try {
      final sanitizedEmail = email.trim().toLowerCase();
      await _repository
          .signInWithEmail(email: sanitizedEmail, password: password)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Connection timed out. Please try again.'),
          );
      state = const AuthState(status: AuthStatus.success);
    } on FirebaseAuthException catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _getAuthErrorMessage(e.code),
      );
    } catch (e) {
      debugPrint('⚠️ Auth signIn error: $e');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _sanitizeError(e.toString()),
      );
    }
  }

  Future<void> signInWithGoogle() async {
    if (state.status == AuthStatus.loading) return; // Prevent double-tap

    state = const AuthState(status: AuthStatus.loading);
    try {
      final credential = await _repository
          .signInWithGoogle()
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Connection timed out. Please try again.'),
          );

      if (credential == null) {
        state = const AuthState(status: AuthStatus.idle);
        return;
      }
      final user = credential.user;
      if (user != null) {
        final exists = await _repository.userProfileExists(user.uid);
        if (!exists) {
          await _repository.createUserProfile(
            uid: user.uid,
            name: user.displayName ?? 'Student',
            email: user.email ?? '',
            photoUrl: user.photoURL,
          );
        }
      }
      state = const AuthState(status: AuthStatus.success);
    } catch (e) {
      debugPrint('⚠️ Auth Google signIn error: $e');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _sanitizeError(e.toString()),
      );
    }
  }

  Future<void> resetPassword(String email) async {
    if (state.status == AuthStatus.loading) return;

    state = const AuthState(status: AuthStatus.loading);
    try {
      final sanitizedEmail = email.trim().toLowerCase();
      await _repository
          .resetPassword(sanitizedEmail)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Connection timed out. Please try again.'),
          );
      state = const AuthState(status: AuthStatus.success);
    } on FirebaseAuthException catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _getAuthErrorMessage(e.code),
      );
    } catch (e) {
      debugPrint('⚠️ Auth resetPassword error: $e');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: _sanitizeError(e.toString()),
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } catch (e) {
      debugPrint('⚠️ Auth signOut error: $e');
    }
    state = const AuthState(status: AuthStatus.idle);
  }

  void resetState() {
    state = const AuthState();
  }

  // Phone OTP Flow
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    int? forceResendingToken,
  }) async {
    if (state.status == AuthStatus.loading) return;
    state = const AuthState(status: AuthStatus.loading);

    await _repository.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      codeSent: (String verificationId, int? resendToken) {
        state = const AuthState(status: AuthStatus.idle);
        onCodeSent(verificationId, resendToken);
      },
      onError: (String errorMessage) {
        state = AuthState(status: AuthStatus.error, errorMessage: errorMessage);
      },
      onAutoVerify: (credential) async {
        try {
          final userCredential = await _repository
              .signInWithPhoneCredential(credential);
          final user = userCredential.user;
          if (user != null) {
            final exists = await _repository.userProfileExists(user.uid);
            if (!exists) {
              await _repository.createUserProfile(
                uid: user.uid,
                name: user.displayName ?? 'Student',
                email: user.email ?? '',
                photoUrl: user.photoURL,
              );
            }
          }
          state = const AuthState(status: AuthStatus.success);
        } catch (e) {
          debugPrint('⚠️ Auto verify error: $e');
          state = AuthState(status: AuthStatus.error, errorMessage: _sanitizeError(e.toString()));
        }
      },
    );
  }

  Future<void> signInWithOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    if (state.status == AuthStatus.loading) return;
    state = const AuthState(status: AuthStatus.loading);

    try {
      final userCredential = await _repository.signInWithOTP(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final user = userCredential.user;
      if (user != null) {
        final exists = await _repository.userProfileExists(user.uid);
        if (!exists) {
          await _repository.createUserProfile(
            uid: user.uid,
            name: user.displayName ?? 'Student',
            email: user.email ?? user.phoneNumber ?? '',
            photoUrl: user.photoURL,
          );
        }
      }
      state = const AuthState(status: AuthStatus.success);
    } on FirebaseAuthException catch (e) {
      state = AuthState(status: AuthStatus.error, errorMessage: _getAuthErrorMessage(e.code));
    } catch (e) {
      debugPrint('⚠️ OTP sign in error: $e');
      state = AuthState(status: AuthStatus.error, errorMessage: _sanitizeError(e.toString()));
    }
  }

  /// Sanitize error messages to never expose internal details to users
  String _sanitizeError(String error) {
    if (error.contains('timed out') || error.contains('timeout')) {
      return 'Connection timed out. Please check your internet and try again.';
    }
    if (error.contains('network') || error.contains('socket') || error.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    }
    return 'Something went wrong. Please try again.';
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});
