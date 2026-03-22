import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/firebase_service.dart';
import '../models/user_model.dart';

// Firebase Auth state
final authStateProvider = StreamProvider<User?>((ref) {
  try {
    return FirebaseService.instance.authStateChanges;
  } catch (e) {
    debugPrint('⚠️ Auth state stream error: $e');
    return Stream.value(null);
  }
});

// Current user profile from Firestore
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      try {
        return FirebaseService.instance
            .userDoc(user.uid)
            .snapshots()
            .map((doc) {
          if (!doc.exists || doc.data() == null) return null;
          try {
            return UserModel.fromMap(doc.data()!);
          } catch (e) {
            debugPrint('⚠️ UserModel parsing error: $e');
            return null;
          }
        }).handleError((error) {
          debugPrint('⚠️ User stream error: $error');
          return null;
        });
      } catch (e) {
        debugPrint('⚠️ User doc stream error: $e');
        return Stream.value(null);
      }
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
});

// Onboarding completion status
final onboardingCompleteProvider = Provider<bool>((ref) {
  try {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool('onboarding_complete') ?? false;
  } catch (e) {
    debugPrint('⚠️ Onboarding check failed: $e');
    return false;
  }
});

// Bottom nav index
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

// Theme Mode Notifier
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final isLight = prefs.getBool(_key);
      if (isLight == null) return ThemeMode.system;
      return isLight ? ThemeMode.light : ThemeMode.dark;
    } catch (_) {
      return ThemeMode.dark; // Default
    }
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setBool(_key, newMode == ThemeMode.light);
    } catch (e) {
      debugPrint('⚠️ Error saving theme preference: $e');
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});

// Locale Notifier
class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'app_locale';

  @override
  Locale build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final langCode = prefs.getString(_key);
      if (langCode == null) return const Locale('en'); // Default to English
      return Locale(langCode);
    } catch (_) {
      return const Locale('en');
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    state = newLocale;
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(_key, newLocale.languageCode);
    } catch (e) {
      debugPrint('⚠️ Error saving locale preference: $e');
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});
