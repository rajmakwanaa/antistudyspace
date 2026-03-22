import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../models/focus_session_model.dart';
import '../repositories/focus_repository.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return FocusRepository();
});

// Focus sessions stream (legacy/general use)
final focusSessionsProvider = StreamProvider<List<FocusSessionModel>>((ref) {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return Stream.value([]);
  return ref.read(focusRepositoryProvider).sessionsStream(uid);
});

// Paginated History State
class PaginatedHistoryState {
  final List<FocusSessionModel> sessions;
  final DocumentSnapshot? lastDoc;
  final bool hasMore;
  final bool isLoading;
  
  const PaginatedHistoryState({
    this.sessions = const [],
    this.lastDoc,
    this.hasMore = true,
    this.isLoading = false,
  });
  
  PaginatedHistoryState copyWith({
    List<FocusSessionModel>? sessions,
    DocumentSnapshot? lastDoc,
    bool? hasMore,
    bool? isLoading,
  }) {
    return PaginatedHistoryState(
      sessions: sessions ?? this.sessions,
      lastDoc: lastDoc ?? this.lastDoc,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PaginatedHistoryNotifier extends StateNotifier<PaginatedHistoryState> {
  final FocusRepository _repository;
  
  PaginatedHistoryNotifier(this._repository) : super(const PaginatedHistoryState()) {
    loadMore();
  }
  
  Future<void> loadMore() async {
    final uid = FirebaseService.instance.currentUid;
    if (uid == null || state.isLoading || !state.hasMore) return;
    
    state = state.copyWith(isLoading: true);
    
    try {
      final result = await _repository.getPaginatedSessions(uid, state.lastDoc);
      final newSessions = result['sessions'] as List<FocusSessionModel>;
      final lastDoc = result['lastDoc'] as DocumentSnapshot?;
      
      state = state.copyWith(
        sessions: [...state.sessions, ...newSessions],
        lastDoc: lastDoc,
        hasMore: newSessions.length >= 20,
        isLoading: false,
      );
    } catch (e) {
      debugPrint('Error loading paginated sessions: $e');
      state = state.copyWith(isLoading: false);
    }
  }
}

final paginatedHistoryProvider = StateNotifierProvider.autoDispose<PaginatedHistoryNotifier, PaginatedHistoryState>((ref) {
  return PaginatedHistoryNotifier(ref.read(focusRepositoryProvider));
});

// Focus timer state
enum FocusPhase { focus, shortBreak, longBreak, completed }

class FocusTimerState {
  final FocusSessionModel? session;
  final FocusPhase phase;
  final Duration remaining;
  final Duration total;
  final bool isRunning;
  final bool isPaused;
  final int completedPomodoros;
  final int totalXpEarned;

  const FocusTimerState({
    this.session,
    this.phase = FocusPhase.focus,
    this.remaining = Duration.zero,
    this.total = Duration.zero,
    this.isRunning = false,
    this.isPaused = false,
    this.completedPomodoros = 0,
    this.totalXpEarned = 0,
  });

  double get progress {
    if (total.inSeconds == 0) return 0;
    return (1 - (remaining.inSeconds / total.inSeconds)).clamp(0.0, 1.0);
  }

  FocusTimerState copyWith({
    FocusSessionModel? session,
    FocusPhase? phase,
    Duration? remaining,
    Duration? total,
    bool? isRunning,
    bool? isPaused,
    int? completedPomodoros,
    int? totalXpEarned,
  }) {
    return FocusTimerState(
      session: session ?? this.session,
      phase: phase ?? this.phase,
      remaining: remaining ?? this.remaining,
      total: total ?? this.total,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      totalXpEarned: totalXpEarned ?? this.totalXpEarned,
    );
  }
}

class FocusTimerNotifier extends StateNotifier<FocusTimerState> {
  final FocusRepository _repository;
  Timer? _timer;
  final AudioService _audio = AudioService.instance;

  FocusTimerNotifier(this._repository) : super(const FocusTimerState());

  /// Enable WakeLock so the screen doesn't sleep during focus
  Future<void> _enableWakeLock() async {
    try {
      await WakelockPlus.enable();
    } catch (e) {
      debugPrint('⚠️ WakeLock enable failed: $e');
    }
  }

  Future<void> _disableWakeLock() async {
    try {
      await WakelockPlus.disable();
    } catch (e) {
      debugPrint('⚠️ WakeLock disable failed: $e');
    }
  }

  /// Call this from the UI when the app lifecycle changes
  void onAppLifecycleChanged(AppLifecycleState lifecycleState) {
    if (state.session == null || !state.isRunning) return;

    if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.inactive) {
      // App going to background — pause audio to save resources
      _audio.pauseSound();
    } else if (lifecycleState == AppLifecycleState.resumed) {
      // App coming back — resume audio if we were playing
      if (!state.isPaused && state.session!.sound != 'none') {
        _audio.resumeSound();
      }
    }
  }

  Future<void> startSession({
    required String uid,
    required String title,
    required int focusDuration,
    required int shortBreakDuration,
    required int longBreakDuration,
    required bool strictMode,
    required String sound,
  }) async {
    try {
      final session = await _repository.createSession(
        uid: uid,
        title: title,
        focusDuration: focusDuration,
        shortBreakDuration: shortBreakDuration,
        longBreakDuration: longBreakDuration,
        strictMode: strictMode,
        sound: sound,
      );

      final duration = Duration(minutes: focusDuration);
      state = FocusTimerState(
        session: session,
        phase: FocusPhase.focus,
        remaining: duration,
        total: duration,
        isRunning: true,
      );

      if (sound != 'none') {
        // Don't await - audio failure should not block session start
        _audio.playSound(sound).catchError((e) {
          debugPrint('⚠️ Audio playback failed: $e');
        });
      }

      // Keep screen on during focus
      await _enableWakeLock();

      _startTimer();
    } catch (e) {
      debugPrint('⚠️ Failed to start focus session: $e');
      state = const FocusTimerState();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (!state.isRunning || state.isPaused) return;

      final newRemaining = state.remaining - const Duration(seconds: 1);
      if (newRemaining.inSeconds <= 0) {
        _onPhaseComplete();
      } else {
        state = state.copyWith(remaining: newRemaining);
      }
    });
  }

  void _onPhaseComplete() {
    final session = state.session;
    if (session == null) {
      // Safety: no session, reset state
      _timer?.cancel();
      state = const FocusTimerState();
      return;
    }

    switch (state.phase) {
      case FocusPhase.focus:
        final pomodoros = state.completedPomodoros + 1;
        final xp = state.totalXpEarned +
            (session.focusDuration * AppConstants.xpPerMinuteFocus).toInt();
        
        if (pomodoros % AppConstants.longBreakInterval == 0) {
          // Long break
          final breakDuration = Duration(minutes: session.longBreakDuration);
          state = state.copyWith(
            phase: FocusPhase.longBreak,
            remaining: breakDuration,
            total: breakDuration,
            completedPomodoros: pomodoros,
            totalXpEarned: xp,
          );
          NotificationService().scheduleBreakFinishedNotification(session.longBreakDuration);
        } else {
          // Short break
          final breakDuration = Duration(minutes: session.shortBreakDuration);
          state = state.copyWith(
            phase: FocusPhase.shortBreak,
            remaining: breakDuration,
            total: breakDuration,
            completedPomodoros: pomodoros,
            totalXpEarned: xp,
          );
          NotificationService().scheduleBreakFinishedNotification(session.shortBreakDuration);
        }
        break;
      case FocusPhase.shortBreak:
      case FocusPhase.longBreak:
        // Back to focus
        final focusDuration = Duration(minutes: session.focusDuration);
        state = state.copyWith(
          phase: FocusPhase.focus,
          remaining: focusDuration,
          total: focusDuration,
        );
        NotificationService().cancelBreakFinishedNotification();
        break;
      case FocusPhase.completed:
        NotificationService().cancelBreakFinishedNotification();
        break;
    }
  }

  void pause() {
    state = state.copyWith(isPaused: true);
    _audio.pauseSound();
  }

  void resume() {
    state = state.copyWith(isPaused: false);
    _audio.resumeSound();
  }

  Future<void> completeSession(String uid) async {
    _timer?.cancel();
    await _audio.stopSound();

    final xp = state.totalXpEarned + AppConstants.xpSessionComplete.toInt();

    if (state.session != null) {
      try {
        await _repository.completeSession(
          uid: uid,
          sessionId: state.session!.sessionId,
          xpEarned: xp,
        );

        // Calculate streak
        int newStreak = 1;
        try {
          final yesterday = DateTime.now().subtract(const Duration(days: 1));
          final yesterdayStart = DateTime(yesterday.year, yesterday.month, yesterday.day);
          final yesterdayEnd = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
          final yesterdaySessions = await _repository.getSessionsInRange(uid, yesterdayStart, yesterdayEnd);
          final hadSessionYesterday = yesterdaySessions.any((s) => s.completed);

          final userDoc = await FirebaseService.instance.userDoc(uid).get();
          final currentStreak = userDoc.data()?['currentStreak'] as int? ?? 0;
          final longestStreak = userDoc.data()?['longestStreak'] as int? ?? 0;

          if (hadSessionYesterday) {
            newStreak = currentStreak + 1;
          }

          final updatedLongest = newStreak > longestStreak ? newStreak : longestStreak;
          final newTotalXp = (userDoc.data()?['xp'] as int? ?? 0) + xp;
          final newLevel = AppConstants.levelFromXp(newTotalXp);

          // Update user stats + streak + level
          await FirebaseService.instance.userDoc(uid).update({
            'totalFocusMinutes': FieldValue.increment(
                state.session!.focusDuration * state.completedPomodoros),
            'totalSessions': FieldValue.increment(1),
            'completedSessions': FieldValue.increment(1),
            'xp': FieldValue.increment(xp),
            'currentStreak': newStreak,
            'longestStreak': updatedLongest,
            'level': newLevel,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          debugPrint('⚠️ Error calculating streak: $e');
          // Fallback: just update basic stats
          await FirebaseService.instance.userDoc(uid).update({
            'totalFocusMinutes': FieldValue.increment(
                state.session!.focusDuration * state.completedPomodoros),
            'totalSessions': FieldValue.increment(1),
            'completedSessions': FieldValue.increment(1),
            'xp': FieldValue.increment(xp),
          });
        }
      } catch (e) {
        debugPrint('⚠️ Failed to save session completion: $e');
        // Still mark as completed locally even if server fails
      }
    }

    state = state.copyWith(
      phase: FocusPhase.completed,
      isRunning: false,
      totalXpEarned: xp,
    );

    // Release WakeLock and cancel notifications
    await _disableWakeLock();
    await NotificationService().cancelBreakFinishedNotification();
  }

  Future<void> cancelSession(String uid) async {
    _timer?.cancel();
    await _audio.stopSound();

    if (state.session != null) {
      try {
        await _repository.cancelSession(
          uid: uid,
          sessionId: state.session!.sessionId,
        );
      } catch (e) {
        debugPrint('⚠️ Failed to cancel session on server: $e');
      }
    }

    state = const FocusTimerState();
    await _disableWakeLock();
    await NotificationService().cancelBreakFinishedNotification();
  }

  void skipPhase() {
    _onPhaseComplete();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audio.stopSound();
    _disableWakeLock();
    super.dispose();
  }
}

final focusTimerProvider =
    StateNotifierProvider<FocusTimerNotifier, FocusTimerState>((ref) {
  return FocusTimerNotifier(ref.read(focusRepositoryProvider));
});
