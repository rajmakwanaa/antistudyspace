import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'l10n/app_localizations.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';
import 'routing/app_router.dart';
import 'core/services/ai_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/dynamic_links_service.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables securely (guarded so missing .env won't crash)
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('⚠️ Could not load .env file: $e — AI Coach will run in offline mode.');
  }

  // Initialize Generative AI Service instance (guarded)
  try {
    AiService().initialize();
  } catch (e) {
    debugPrint('⚠️ AI Service initialization failed: $e');
  }

  // Initialize core services
  try {
    debugPrint('Initializing app services...');
    
    await NotificationService().initialize();
    await NotificationService().scheduleDailyReminder();
    debugPrint('NotificationService initialized and reminders scheduled');
  } catch (e) {
    debugPrint('⚠️ Core service initialization failed: $e');
  }

  // Global error handler for uncaught async errors
  await runZonedGuarded(() async {
    // Initialize Firebase with error handling
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Initialize Firebase Crashlytics
      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      // Enable Firebase Analytics collection
      try {
        await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
      } catch (_) {
        // Analytics not critical - continue
      }

      // Enable Firebase Performance Monitoring
      try {
        await FirebasePerformance.instance
            .setPerformanceCollectionEnabled(true);
      } catch (_) {
        // Performance not critical - continue
      }
    } catch (e) {
      debugPrint('⚠️ Firebase initialization failed: $e');
      // App will still run but without Firebase features
    }

    // Initialize Firebase App Check (protects against bots)
    try {
      await FirebaseAppCheck.instance.activate(
        androidProvider: kDebugMode
            ? AndroidProvider.debug
            : AndroidProvider.playIntegrity,
      );
    } catch (e) {
      debugPrint('⚠️ Firebase App Check activation failed: $e');
    }

    // Initialize Connectivity monitoring
    try {
      ConnectivityService.instance.initialize();
    } catch (e) {
      debugPrint('⚠️ Connectivity service init failed: $e');
    }

    // Override the default ErrorWidget for release mode
    if (kReleaseMode) {
      ErrorWidget.builder = (FlutterErrorDetails details) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF0A0E21),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        size: 48,
                        color: Color(0xFF6C63FF),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Something went wrong',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Please restart the app. If the issue persists, try clearing the app data.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFB0B3C5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      };
    }

    // Initialize SharedPreferences with error handling
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('⚠️ SharedPreferences initialization failed: $e');
    }

    runApp(
      ProviderScope(
        overrides: [
          if (prefs != null)
            sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const StudySpaceApp(),
      ),
    );
  }, (error, stackTrace) {
    // Catch any uncaught errors in the zone
    debugPrint('⚠️ Uncaught error: $error');
    debugPrint('Stack trace: $stackTrace');
    try {
      FirebaseCrashlytics.instance.recordError(error, stackTrace);
    } catch (_) {
      // Crashlytics might not be initialized
    }
  });
}

class StudySpaceApp extends ConsumerStatefulWidget {
  const StudySpaceApp({super.key});

  @override
  ConsumerState<StudySpaceApp> createState() => _StudySpaceAppState();
}

class _StudySpaceAppState extends ConsumerState<StudySpaceApp> {
  bool _linksInitialized = false;

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    if (!_linksInitialized) {
      _linksInitialized = true;
      // Initialize dynamic links listener asynchronously
      WidgetsBinding.instance.addPostFrameCallback((_) {
        DynamicLinksService.initLinks(router);
      });
    }

    return MaterialApp.router(
      title: 'StudySpace AI',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
      builder: (context, child) {
        // Add a global error boundary for widgets
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.noScaling),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
