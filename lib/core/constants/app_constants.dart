class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'StudySpace AI';
  static const String appVersion = '1.0.0';

  // Focus Defaults
  static const int defaultFocusDuration = 25;
  static const int defaultShortBreak = 5;
  static const int defaultLongBreak = 15;
  static const int maxFocusDuration = 120;
  static const int minFocusDuration = 5;
  static const int maxBreakDuration = 30;
  static const int minBreakDuration = 1;
  static const int longBreakInterval = 4;

  // Gamification
  static const int xpPerMinuteFocus = 2;
  static const int xpSessionComplete = 50;
  static const int xpStreak = 25;
  static const int xpAchievement = 100;
  static const int maxLevel = 100;

  static int xpForLevel(int level) => (level * level * 50) + (level * 100);

  static int levelFromXp(int xp) {
    int level = 1;
    while (level < maxLevel && xp >= xpForLevel(level + 1)) {
      level++;
    }
    return level;
  }

  static double levelProgress(int xp) {
    final currentLevel = levelFromXp(xp);
    if (currentLevel >= maxLevel) return 1.0;
    final currentLevelXp = xpForLevel(currentLevel);
    final nextLevelXp = xpForLevel(currentLevel + 1);
    final progress = (xp - currentLevelXp) / (nextLevelXp - currentLevelXp);
    return progress.clamp(0.0, 1.0);
  }

  // Room
  static const int maxRoomMembers = 20;
  static const int joinCodeLength = 6;

  // Activity Categories
  static const String categoryFocus = 'focus';
  static const String categoryDistraction = 'distraction';
  static const String categoryBreak = 'break';

  // SharedPreferences Keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyStrictModePin = 'strict_mode_pin';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyDarkMode = 'dark_mode';
  static const String keySelectedSound = 'selected_sound';

  // Sound Options
  static const List<Map<String, String>> availableSounds = [
    {'id': 'none', 'name': 'None', 'icon': '🔇'},
    {'id': 'rain', 'name': 'Rain', 'icon': '🌧️'},
    {'id': 'forest', 'name': 'Forest', 'icon': '🌲'},
    {'id': 'ocean', 'name': 'Ocean Waves', 'icon': '🌊'},
    {'id': 'fire', 'name': 'Fireplace', 'icon': '🔥'},
    {'id': 'whitenoise', 'name': 'White Noise', 'icon': '📻'},
    {'id': 'lofi', 'name': 'Lo-Fi Beats', 'icon': '🎵'},
    {'id': 'birds', 'name': 'Bird Songs', 'icon': '🐦'},
    {'id': 'cafe', 'name': 'Café Ambience', 'icon': '☕'},
  ];

  // Achievement Definitions
  static const List<Map<String, dynamic>> achievementDefinitions = [
    {
      'id': 'first_session',
      'title': 'First Steps',
      'description': 'Complete your first focus session',
      'icon': '🎯',
      'xpReward': 100,
      'ruleType': 'sessions_completed',
      'ruleValue': 1,
    },
    {
      'id': 'focus_10',
      'title': 'Getting Focused',
      'description': 'Complete 10 focus sessions',
      'icon': '🔥',
      'xpReward': 200,
      'ruleType': 'sessions_completed',
      'ruleValue': 10,
    },
    {
      'id': 'focus_50',
      'title': 'Focus Master',
      'description': 'Complete 50 focus sessions',
      'icon': '⚡',
      'xpReward': 500,
      'ruleType': 'sessions_completed',
      'ruleValue': 50,
    },
    {
      'id': 'focus_100',
      'title': 'Legendary Focus',
      'description': 'Complete 100 focus sessions',
      'icon': '👑',
      'xpReward': 1000,
      'ruleType': 'sessions_completed',
      'ruleValue': 100,
    },
    {
      'id': 'streak_3',
      'title': 'On a Roll',
      'description': 'Maintain a 3-day streak',
      'icon': '🔥',
      'xpReward': 150,
      'ruleType': 'streak',
      'ruleValue': 3,
    },
    {
      'id': 'streak_7',
      'title': 'Week Warrior',
      'description': 'Maintain a 7-day streak',
      'icon': '💪',
      'xpReward': 300,
      'ruleType': 'streak',
      'ruleValue': 7,
    },
    {
      'id': 'streak_30',
      'title': 'Monthly Master',
      'description': 'Maintain a 30-day streak',
      'icon': '🏆',
      'xpReward': 1000,
      'ruleType': 'streak',
      'ruleValue': 30,
    },
    {
      'id': 'minutes_60',
      'title': 'Hour Power',
      'description': 'Accumulate 60 minutes of focus time',
      'icon': '⏰',
      'xpReward': 100,
      'ruleType': 'total_minutes',
      'ruleValue': 60,
    },
    {
      'id': 'minutes_600',
      'title': 'Study Marathon',
      'description': 'Accumulate 10 hours of focus time',
      'icon': '📚',
      'xpReward': 500,
      'ruleType': 'total_minutes',
      'ruleValue': 600,
    },
    {
      'id': 'minutes_3000',
      'title': 'Scholar',
      'description': 'Accumulate 50 hours of focus time',
      'icon': '🎓',
      'xpReward': 2000,
      'ruleType': 'total_minutes',
      'ruleValue': 3000,
    },
    {
      'id': 'level_5',
      'title': 'Level Up!',
      'description': 'Reach Level 5',
      'icon': '⭐',
      'xpReward': 200,
      'ruleType': 'level',
      'ruleValue': 5,
    },
    {
      'id': 'level_10',
      'title': 'Double Digits',
      'description': 'Reach Level 10',
      'icon': '🌟',
      'xpReward': 500,
      'ruleType': 'level',
      'ruleValue': 10,
    },
    {
      'id': 'room_join',
      'title': 'Social Learner',
      'description': 'Join your first study room',
      'icon': '🤝',
      'xpReward': 100,
      'ruleType': 'rooms_joined',
      'ruleValue': 1,
    },
    {
      'id': 'template_create',
      'title': 'Template Maker',
      'description': 'Create your first study template',
      'icon': '📋',
      'xpReward': 50,
      'ruleType': 'templates_created',
      'ruleValue': 1,
    },
  ];

  // Motivational Quotes
  static const List<String> motivationalQuotes = [
    "The secret of getting ahead is getting started.",
    "Focus on being productive instead of busy.",
    "Small daily improvements over time lead to stunning results.",
    "Don't wish it were easier. Wish you were better.",
    "Success is the sum of small efforts, repeated day in and day out.",
    "The only way to do great work is to love what you do.",
    "It does not matter how slowly you go as long as you do not stop.",
    "Your limitation—it's only your imagination.",
    "Push yourself, because no one else is going to do it for you.",
    "Great things never come from comfort zones.",
    "Dream it. Wish it. Do it.",
    "Stay focused and never give up.",
    "Believe you can and you're halfway there.",
    "The harder you work for something, the greater you'll feel when you achieve it.",
    "Don't stop when you're tired. Stop when you're done.",
  ];
}
