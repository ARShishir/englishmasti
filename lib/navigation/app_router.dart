// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_provider.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/practice/presentation/practice_screen.dart';
import '../features/vocabulary/presentation/vocabulary_screen.dart';
import '../features/vocabulary/presentation/vocabulary_detail_screen.dart';
import '../features/flashcard/presentation/flashcard_screen.dart';
import '../features/quiz/presentation/quiz_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import 'main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isLoggedIn = authState.asData?.value.session != null;
      final prefs = await SharedPreferences.getInstance();
      final onboardingDone = prefs.getBool('onboardingDone') ?? false;
      final loc = state.matchedLocation;

      if (loc == '/') return null;

      if (!isLoggedIn) {
        if (!onboardingDone && loc != '/onboarding') {
          return '/onboarding';
        }
        if (onboardingDone && loc != '/login' && loc != '/signup') {
          return '/login';
        }
      } else {
        if (loc == '/login' || loc == '/signup' || loc == '/onboarding') {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, __) => const SignupScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/practice',
            builder: (_, __) => const PracticeScreen(),
          ),
          GoRoute(
            path: '/vocabulary',
            builder: (_, __) => const VocabularyScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => VocabularyDetailScreen(
                  id: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/flashcard',
            builder: (_, __) => const FlashcardScreen(),
          ),
          GoRoute(
            path: '/quiz',
            builder: (_, __) => const QuizScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
