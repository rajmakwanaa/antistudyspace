import 'package:flutter_test/flutter_test.dart';
import 'package:study_space_ai/models/user_model.dart';
import 'package:study_space_ai/models/focus_session_model.dart';
import 'package:study_space_ai/core/utils/helpers.dart';
import 'package:study_space_ai/core/constants/app_constants.dart';

void main() {
  // ──────────────────────────────────────────────
  // UserModel Tests
  // ──────────────────────────────────────────────
  group('UserModel', () {
    test('fromMap returns valid model with all fields', () {
      final map = {
        'uid': 'test-uid',
        'name': 'Test User',
        'email': 'test@email.com',
        'photoUrl': 'https://example.com/photo.jpg',
        'bio': 'A test bio',
        'dailyGoalMinutes': 60,
        'totalFocusMinutes': 120,
        'totalDistractionMinutes': 30,
        'totalSessions': 10,
        'completedSessions': 8,
        'currentStreak': 3,
        'longestStreak': 7,
        'xp': 500,
        'level': 5,
        'onboardingCompleted': true,
        'notificationsEnabled': false,
        'reminderEnabled': true,
      };

      final user = UserModel.fromMap(map);

      expect(user.uid, 'test-uid');
      expect(user.name, 'Test User');
      expect(user.email, 'test@email.com');
      expect(user.photoUrl, 'https://example.com/photo.jpg');
      expect(user.bio, 'A test bio');
      expect(user.dailyGoalMinutes, 60);
      expect(user.totalFocusMinutes, 120);
      expect(user.xp, 500);
      expect(user.level, 5);
      expect(user.onboardingCompleted, true);
      expect(user.notificationsEnabled, false);
    });

    test('fromMap returns safe defaults for missing fields', () {
      final user = UserModel.fromMap({});

      expect(user.uid, '');
      expect(user.name, '');
      expect(user.email, '');
      expect(user.photoUrl, isNull);
      expect(user.bio, isNull);
      expect(user.dailyGoalMinutes, 120);
      expect(user.totalFocusMinutes, 0);
      expect(user.xp, 0);
      expect(user.level, 1);
      expect(user.onboardingCompleted, false);
    });

    test('copyWith updates only specified fields', () {
      final user = UserModel.fromMap({
        'uid': 'uid1',
        'name': 'Original',
        'email': 'a@b.com',
      });

      final updated = user.copyWith(name: 'Updated Name', xp: 999);

      expect(updated.name, 'Updated Name');
      expect(updated.xp, 999);
      expect(updated.uid, 'uid1'); // Unchanged
      expect(updated.email, 'a@b.com'); // Unchanged
    });

    test('toMap roundtrip preserves data', () {
      final user = UserModel.fromMap({
        'uid': 'roundtrip',
        'name': 'RT User',
        'email': 'rt@x.com',
        'xp': 123,
      });

      final map = user.toMap();
      expect(map['uid'], 'roundtrip');
      expect(map['name'], 'RT User');
      expect(map['xp'], 123);
    });
  });

  // ──────────────────────────────────────────────
  // FocusSessionModel Tests
  // ──────────────────────────────────────────────
  group('FocusSessionModel', () {
    test('fromMap returns valid session with defaults', () {
      final session = FocusSessionModel.fromMap({});

      expect(session.sessionId, '');
      expect(session.title, 'Focus Session');
      expect(session.focusDuration, 25);
      expect(session.shortBreakDuration, 5);
      expect(session.longBreakDuration, 15);
      expect(session.strictMode, false);
      expect(session.sound, 'none');
      expect(session.completed, false);
      expect(session.xpEarned, 0);
    });

    test('actualFocusMinutes returns 0 when no start/end', () {
      final session = FocusSessionModel.fromMap({});
      expect(session.actualFocusMinutes, 0);
    });

    test('copyWith updates only specified fields', () {
      final session = FocusSessionModel.fromMap({
        'sessionId': 's1',
        'title': 'Study Math',
        'focusDuration': 30,
      });

      final updated = session.copyWith(completed: true, xpEarned: 50);

      expect(updated.completed, true);
      expect(updated.xpEarned, 50);
      expect(updated.title, 'Study Math'); // Unchanged
      expect(updated.focusDuration, 30); // Unchanged
    });
  });

  // ──────────────────────────────────────────────
  // Helpers Tests
  // ──────────────────────────────────────────────
  group('Helpers', () {
    test('formatDuration formats minutes < 60', () {
      expect(Helpers.formatDuration(45), '45m');
    });

    test('formatDuration formats exact hours', () {
      expect(Helpers.formatDuration(120), '2h');
    });

    test('formatDuration formats hours + minutes', () {
      expect(Helpers.formatDuration(90), '1h 30m');
    });

    test('formatDuration handles zero', () {
      expect(Helpers.formatDuration(0), '0m');
    });

    test('formatTimerDuration formats mm:ss', () {
      expect(Helpers.formatTimerDuration(const Duration(minutes: 5, seconds: 30)), '05:30');
      expect(Helpers.formatTimerDuration(const Duration(seconds: 9)), '00:09');
      expect(Helpers.formatTimerDuration(Duration.zero), '00:00');
    });

    test('calculateProductivityScore returns correct percentages', () {
      expect(Helpers.calculateProductivityScore(80, 20), 80.0);
      expect(Helpers.calculateProductivityScore(0, 0), 0.0);
      expect(Helpers.calculateProductivityScore(100, 0), 100.0);
      expect(Helpers.calculateProductivityScore(0, 100), 0.0);
    });

    test('getGreeting returns appropriate greeting', () {
      final greeting = Helpers.getGreeting();
      expect(greeting, isNotEmpty);
      expect(
        ['Good Morning', 'Good Afternoon', 'Good Evening'].contains(greeting),
        isTrue,
      );
    });

    test('getLevelTitle returns correct title for each tier', () {
      expect(Helpers.getLevelTitle(1), 'Beginner');
      expect(Helpers.getLevelTitle(5), 'Learner');
      expect(Helpers.getLevelTitle(10), 'Dedicated');
      expect(Helpers.getLevelTitle(15), 'Intermediate');
      expect(Helpers.getLevelTitle(20), 'Advanced');
      expect(Helpers.getLevelTitle(30), 'Expert');
      expect(Helpers.getLevelTitle(40), 'Master');
      expect(Helpers.getLevelTitle(50), 'Grandmaster');
    });

    test('getProductivityLabel returns correct label', () {
      expect(Helpers.getProductivityLabel(85), 'Excellent');
      expect(Helpers.getProductivityLabel(65), 'Good');
      expect(Helpers.getProductivityLabel(45), 'Average');
      expect(Helpers.getProductivityLabel(20), 'Needs Improvement');
    });

    test('isSameDay correctly compares dates', () {
      final a = DateTime(2026, 3, 20, 10, 30);
      final b = DateTime(2026, 3, 20, 22, 45);
      final c = DateTime(2026, 3, 21, 0, 0);

      expect(Helpers.isSameDay(a, b), isTrue);
      expect(Helpers.isSameDay(a, c), isFalse);
    });

    test('generateJoinCode returns 6-char alphanumeric code', () {
      final code = Helpers.generateJoinCode();
      expect(code.length, 6);
      expect(RegExp(r'^[A-Z0-9]{6}$').hasMatch(code), isTrue);
    });

    test('getWeekKey returns valid year_week format', () {
      final key = Helpers.getWeekKey();
      expect(RegExp(r'^\d{4}_W\d+$').hasMatch(key), isTrue);
    });
  });

  // ──────────────────────────────────────────────
  // AppConstants Tests
  // ──────────────────────────────────────────────
  group('AppConstants', () {
    test('xpForLevel increases with level', () {
      expect(AppConstants.xpForLevel(2), greaterThan(AppConstants.xpForLevel(1)));
      expect(AppConstants.xpForLevel(10), greaterThan(AppConstants.xpForLevel(5)));
    });

    test('levelFromXp is inverse of xpForLevel', () {
      expect(AppConstants.levelFromXp(0), 1);
      expect(AppConstants.levelFromXp(AppConstants.xpForLevel(5)), greaterThanOrEqualTo(4));
    });

    test('levelProgress returns 0-1 range', () {
      final progress = AppConstants.levelProgress(100);
      expect(progress, greaterThanOrEqualTo(0.0));
      expect(progress, lessThanOrEqualTo(1.0));
    });

    test('levelProgress returns 1.0 at max level', () {
      final maxXp = AppConstants.xpForLevel(AppConstants.maxLevel) + 99999;
      expect(AppConstants.levelProgress(maxXp), 1.0);
    });

    test('constants have expected values', () {
      expect(AppConstants.defaultFocusDuration, 25);
      expect(AppConstants.defaultShortBreak, 5);
      expect(AppConstants.xpPerMinuteFocus, 2);
      expect(AppConstants.xpSessionComplete, 50);
      expect(AppConstants.longBreakInterval, 4);
      expect(AppConstants.maxLevel, 100);
    });
  });
}
