// ignore_for_file: unused_local_variable, unused_import

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/user_model.dart';
import '../../../core/theme/app_colors.dart';

// ── PROFILE PROVIDER ─────────────────────────────────
final profileProvider = FutureProvider.family<Map<String, dynamic>?, String>(
  (ref, userId) async {
    final profile = await ref.read(userProfileProvider(userId).future);
    if (profile == null) return null;

    final streak = await ref.read(dailyStreakProvider(userId).future);
    final progress = await ref.read(userAllProgressProvider(userId).future);
    final favorites = await ref.read(userFavoritesProvider(userId).future);
    final attempts = await ref.read(practiceAttemptsProvider(userId).future);

    final totalAttempts = attempts.length;
    final correctAttempts = attempts.where((a) => a.isCorrect).length;
    final accuracy = totalAttempts > 0
        ? (correctAttempts / totalAttempts) * 100
        : 0.0;

    final wordsLearned = progress.where((p) => p.mastered).length;

    return {
      'name': profile.name,
      'email': profile.email,
      'totalXP': profile.totalXP,
      'dailyStreak': streak?.streakCount ?? 0,
      'totalWordsLearned': wordsLearned,
      'accuracy': accuracy,
    };
  },
);

// ── ACHIEVEMENTS PROVIDER ────────────────────────────
final achievementsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, userId) async {
    final profile = await ref.read(userProfileProvider(userId).future);
    final streak = await ref.read(dailyStreakProvider(userId).future);
    final progress = await ref.read(userAllProgressProvider(userId).future);
    final attempts = await ref.read(practiceAttemptsProvider(userId).future);

    final streakCount = streak?.streakCount ?? 0;
    final wordsMastered = progress.where((p) => p.mastered).length;
    final totalCorrect = attempts.where((a) => a.isCorrect).length;
    final totalAttempts = attempts.length;
    final accuracy = totalAttempts > 0 ? (totalCorrect / totalAttempts) * 100 : 0.0;

    return [
      {
        'title': '🔥 Streak Starter',
        'description': '3-day streak',
        'icon': '🔥',
        'unlocked': streakCount >= 3,
        'color': AppColors.primary,
      },
      {
        'title': '📚 Word Explorer',
        'description': '50 words learned',
        'icon': '📚',
        'unlocked': wordsMastered >= 50,
        'color': AppColors.success,
      },
      {
        'title': '⭐ XP Hunter',
        'description': '500 XP earned',
        'icon': '⭐',
        'unlocked': (profile?.totalXP ?? 0) >= 500,
        'color': AppColors.accent,
      },
      {
        'title': '🏆 Quiz Master',
        'description': '10/10 quiz score',
        'icon': '🏆',
        'unlocked': false,
        'color': AppColors.primaryLight,
      },
      {
        'title': '💡 Vocabulary Pro',
        'description': '100 words learned',
        'icon': '💡',
        'unlocked': wordsMastered >= 100,
        'color': AppColors.accent,
      },
      {
        'title': '🎯 Perfect Practice',
        'description': '100% accuracy session',
        'icon': '🎯',
        'unlocked': accuracy >= 100.0,
        'color': AppColors.success,
      },
    ];
  },
);
