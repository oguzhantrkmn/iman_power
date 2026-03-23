import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/dashboard/presentation/dashboard_shell.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/prayer_times/presentation/prayer_times_screen.dart';
import '../../features/dhikr/presentation/dhikr_screen.dart';
import '../../features/content/presentation/content_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/qibla/presentation/qibla_screen.dart';
import '../../features/reflections/presentation/reflections_screen.dart';

/// İmanPower — App Router Configuration
/// Using GoRouter with shell route for bottom navigation
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Main App Shell with Bottom Nav
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => DashboardShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/prayer-times',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PrayerTimesScreen(),
            ),
          ),
          GoRoute(
            path: '/dhikr',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DhikrScreen(),
            ),
          ),
          GoRoute(
            path: '/content',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ContentScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),

      // Full-screen routes
      GoRoute(
        path: '/qibla',
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        path: '/reflections',
        builder: (context, state) => const ReflectionsScreen(),
      ),
    ],
  );
}
