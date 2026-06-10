import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/signup_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/practice/presentation/practice_screen.dart';
import 'features/vocabulary/presentation/vocabulary_screen.dart';
import 'features/vocabulary/presentation/vocabulary_detail_screen.dart';
import 'features/flashcard/presentation/flashcard_screen.dart';
import 'features/quiz/presentation/quiz_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'navigation/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    final isLoggedIn = Supabase.instance.client.auth.currentUser != null;
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool('onboardingDone') ?? false;
    final loc = state.matchedLocation;

    if (loc == '/') return null;

    if (!isLoggedIn) {
      if (!onboardingDone && loc != '/onboarding') return '/onboarding';
      if (onboardingDone && loc != '/login' && loc != '/signup') return '/login';
    } else {
      if (loc == '/login' || loc == '/signup' || loc == '/onboarding') return '/home';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/practice', builder: (_, __) => const PracticeScreen()),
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
        GoRoute(path: '/flashcard', builder: (_, __) => const FlashcardScreen()),
        GoRoute(path: '/quiz', builder: (_, __) => const QuizScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      ],
    ),
  ],
);
