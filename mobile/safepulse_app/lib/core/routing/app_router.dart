import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/labs/presentation/lab_upload_screen.dart';
import '../../features/onboarding/presentation/language_selector_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/shell/presentation/main_shell_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/symptoms/presentation/symptoms_screen.dart';
import '../../features/map/presentation/map_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../providers/app_providers.dart';

class _RouterRefreshListenable extends ChangeNotifier {
  _RouterRefreshListenable(Ref ref) {
    ref.listen<AuthSessionState>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _RouterRefreshListenable(ref);
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final loc = state.matchedLocation;

      if (loc == '/splash') {
        return null;
      }

      if (auth.status == AuthStatus.unknown) {
        return '/splash';
      }

      const publicRoutes = {
        '/language',
        '/welcome',
        '/onboarding',
        '/login',
        '/register',
      };
      final isPublic = publicRoutes.contains(loc);

      if (!auth.isAuthenticated && !isPublic) {
        return '/login';
      }

      if (auth.isAuthenticated &&
          (loc == '/login' || loc == '/register' || loc == '/welcome')) {
        return auth.onboardingCompleted ? '/home' : '/lab-upload?onboarding=1';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/language',
        builder: (_, _) => const LanguageSelectorScreen(),
      ),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/alerts', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/lab-upload',
        builder: (_, state) => LabUploadScreen(
          fromOnboarding: state.uri.queryParameters['onboarding'] == '1',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/symptoms',
                builder: (context, _) => const SymptomsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/map', builder: (context, _) => const MapScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, _) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
