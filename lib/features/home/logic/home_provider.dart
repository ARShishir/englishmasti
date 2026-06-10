// ignore_for_file: unused_import

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/models.dart';

class HomeStats {
  final String name;
  final int streak;
  final int totalXP;
  final int wordsLearned;
  final double accuracy;

  HomeStats({
    required this.name,
    required this.streak,
    required this.totalXP,
    required this.wordsLearned,
    required this.accuracy,
  });
}

final homeStatsProvider = FutureProvider.family<HomeStats, String>((ref, userId) async {
  final profileAsync = ref.read(userProfileProvider(userId).future);
  final streakAsync = ref.read(dailyStreakProvider(userId).future);
  final progressAsync = ref.read(userAllProgressProvider(userId).future);
  final favoritesAsync = ref.read(userFavoritesProvider(userId).future);
  final attemptsAsync = ref.read(practiceAttemptsProvider(userId).future);

  final results = await Future.wait([
    profileAsync,
    streakAsync,
    progressAsync,
    favoritesAsync,
    attemptsAsync,
  ]);

  final profile = results[0] as UserModel?;
  final streak = results[1] as DailyStreakModel?;
  final progress = results[2] as List<UserProgressModel>;
  final attempts = results[4] as List<PracticeAttemptModel>;

  final totalAttempts = attempts.length;
  final correctAttempts = attempts.where((a) => a.isCorrect).length;
  final accuracy = totalAttempts > 0
      ? (correctAttempts / totalAttempts) * 100
      : 0.0;

  final wordsLearned = progress.where((p) => p.mastered).length;

  return HomeStats(
    name: profile?.name ?? 'Learner',
    streak: streak?.streakCount ?? 0,
    totalXP: profile?.totalXP ?? 0,
    wordsLearned: wordsLearned,
    accuracy: accuracy,
  );
});
