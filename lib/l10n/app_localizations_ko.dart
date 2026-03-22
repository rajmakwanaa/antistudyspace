// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'StudySpace';

  @override
  String get tabFocus => '집중';

  @override
  String get tabProfile => '프로필';

  @override
  String get tabSettings => '설정';

  @override
  String get tabDashboard => '대시보드';

  @override
  String get tabAICoach => 'AI 코치';

  @override
  String get startSessionBtn => '세션 시작';

  @override
  String get cancelSessionBtn => '세션 취소';

  @override
  String get focusTimerTitle => '집중 타이머';

  @override
  String get dailyGoalProgress => '일일 목표';

  @override
  String get completedSessions => '완료된 세션';

  @override
  String get totalFocusTime => '총 집중 시간';

  @override
  String get levelRank => '등급';

  @override
  String get settingsLanguage => '언어';
}
