import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_providers.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/phone_auth_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/focus/screens/focus_setup_screen.dart';
import '../features/focus/screens/focus_running_screen.dart';
import '../features/focus/screens/break_screen.dart';
import '../features/focus/screens/session_complete_screen.dart';
import '../features/focus/screens/focus_history_screen.dart';
import '../features/activity/screens/activity_tracking_screen.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/templates/screens/templates_list_screen.dart';
import '../features/templates/screens/create_template_screen.dart';
import '../features/templates/screens/edit_template_screen.dart';
import '../features/rooms/screens/rooms_list_screen.dart';
import '../features/rooms/screens/create_room_screen.dart';
import '../features/rooms/screens/join_room_screen.dart';
import '../features/rooms/screens/room_detail_screen.dart';
import '../features/rooms/screens/edit_room_screen.dart';
import '../features/leaderboard/screens/leaderboard_screen.dart';
import '../features/profile/screens/profile_edit_screen.dart';
import '../features/achievements/screens/achievements_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/settings/screens/notification_settings_screen.dart';
import '../features/settings/screens/strict_pin_screen.dart';
import '../features/settings/screens/permission_guide_screen.dart';
import '../features/settings/screens/privacy_policy_screen.dart';
import '../features/settings/screens/terms_screen.dart';
import '../features/sounds/screens/sounds_screen.dart';
import '../features/ai_coach/screens/ai_coach_screen.dart';
import '../features/blocker/screens/blocker_screen.dart';
import '../features/focus/widgets/focus_lifecycle_wrapper.dart';
import '../core/widgets/offline_banner.dart';
import 'shell_screen.dart';

// ─── Transition helpers ──────────────────────────────────────
CustomTransitionPage<void> _slideFadePage({
  required Widget child,
  required GoRouterState state,
  Offset beginOffset = const Offset(1.0, 0.0),
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(begin: beginOffset, end: Offset.zero)
              .animate(curve),
          child: child,
        ),
      );
    },
  );
}

CustomTransitionPage<void> _fadePage({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
        child: child,
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final onboardingComplete = ref.watch(onboardingCompleteProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnSplash = state.matchedLocation == '/splash';
      final isOnOnboarding = state.matchedLocation == '/onboarding';
      final isOnAuth = state.matchedLocation.startsWith('/auth');

      // Don't redirect from splash
      if (isOnSplash) return null;

      // Not logged in, go to auth
      if (!isLoggedIn && !isOnAuth && !isOnOnboarding) {
        return onboardingComplete ? '/auth/login' : '/onboarding';
      }

      // Logged in but on auth page, go to dashboard
      if (isLoggedIn && isOnAuth) return '/dashboard';

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _fadePage(
          child: const OnboardingScreen(),
          state: state,
        ),
      ),
      // Auth routes — slide up
      GoRoute(
        path: '/auth/login',
        pageBuilder: (context, state) => _slideFadePage(
          child: const LoginScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/auth/signup',
        pageBuilder: (context, state) => _slideFadePage(
          child: const SignupScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        pageBuilder: (context, state) => _slideFadePage(
          child: const ForgotPasswordScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/auth/phone',
        pageBuilder: (context, state) => _slideFadePage(
          child: const PhoneAuthScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/auth/otp',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra == null ||
              extra['verificationId'] == null ||
              extra['phoneNumber'] == null) {
            return _slideFadePage(
                child: const PhoneAuthScreen(), state: state);
          }
          return _slideFadePage(
            child: OtpScreen(
              verificationId: extra['verificationId'] as String,
              phoneNumber: extra['phoneNumber'] as String,
              resendToken: extra['resendToken'] as int?,
            ),
            state: state,
            beginOffset: const Offset(1.0, 0.0),
          );
        },
      ),
      // Main app shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => OfflineBanner(
          child: ShellScreen(child: child),
        ),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/activity',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ActivityTrackingScreen(),
            ),
          ),
          GoRoute(
            path: '/rooms',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RoomsListScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      // Focus routes — slide left
      GoRoute(
        path: '/focus/setup',
        pageBuilder: (context, state) => _slideFadePage(
          child: const FocusSetupScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/focus/running',
        pageBuilder: (context, state) => _slideFadePage(
          child: const FocusLifecycleWrapper(child: FocusRunningScreen()),
          state: state,
        ),
      ),
      GoRoute(
        path: '/focus/break',
        pageBuilder: (context, state) => _slideFadePage(
          child: const BreakScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/focus/complete',
        pageBuilder: (context, state) => _fadePage(
          child: const SessionCompleteScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/focus/history',
        pageBuilder: (context, state) => _slideFadePage(
          child: const FocusHistoryScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        pageBuilder: (context, state) => _slideFadePage(
          child: const ProfileEditScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/ai-coach',
        pageBuilder: (context, state) => _slideFadePage(
          child: const AiCoachScreen(),
          state: state,
        ),
      ),
      // Analytics
      GoRoute(
        path: '/analytics',
        pageBuilder: (context, state) => _slideFadePage(
          child: const AnalyticsScreen(),
          state: state,
        ),
      ),
      // Templates
      GoRoute(
        path: '/templates',
        pageBuilder: (context, state) => _slideFadePage(
          child: const TemplatesListScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/templates/create',
        pageBuilder: (context, state) => _slideFadePage(
          child: const CreateTemplateScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/templates/edit/:id',
        pageBuilder: (context, state) => _slideFadePage(
          child: EditTemplateScreen(
            templateId: state.pathParameters['id']!,
          ),
          state: state,
        ),
      ),
      // Rooms
      GoRoute(
        path: '/rooms/create',
        pageBuilder: (context, state) => _slideFadePage(
          child: const CreateRoomScreen(),
          state: state,
          beginOffset: const Offset(0, 0.15),
        ),
      ),
      GoRoute(
        path: '/rooms/join',
        pageBuilder: (context, state) => _slideFadePage(
          child: const JoinRoomScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/rooms/:id',
        pageBuilder: (context, state) => _slideFadePage(
          child: RoomDetailScreen(roomId: state.pathParameters['id']!),
          state: state,
        ),
      ),
      GoRoute(
        path: '/rooms/:id/edit',
        pageBuilder: (context, state) => _slideFadePage(
          child: EditRoomScreen(roomId: state.pathParameters['id']!),
          state: state,
        ),
      ),
      // Leaderboard + Achievements
      GoRoute(
        path: '/leaderboard',
        pageBuilder: (context, state) => _slideFadePage(
          child: const LeaderboardScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/achievements',
        pageBuilder: (context, state) => _slideFadePage(
          child: const AchievementsScreen(),
          state: state,
        ),
      ),
      // Settings
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => _slideFadePage(
          child: const SettingsScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/settings/notifications',
        pageBuilder: (context, state) => _slideFadePage(
          child: const NotificationSettingsScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/settings/strict-pin',
        pageBuilder: (context, state) => _slideFadePage(
          child: const StrictPinScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/settings/permissions',
        pageBuilder: (context, state) => _slideFadePage(
          child: const PermissionGuideScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/settings/privacy',
        pageBuilder: (context, state) => _slideFadePage(
          child: const PrivacyPolicyScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/settings/terms',
        pageBuilder: (context, state) => _slideFadePage(
          child: const TermsScreen(),
          state: state,
        ),
      ),
      // Sounds
      GoRoute(
        path: '/sounds',
        pageBuilder: (context, state) => _slideFadePage(
          child: const SoundsScreen(),
          state: state,
        ),
      ),
      // Blocker
      GoRoute(
        path: '/blocker',
        pageBuilder: (context, state) => _slideFadePage(
          child: const BlockerScreen(),
          state: state,
        ),
      ),
    ],
  );
});
