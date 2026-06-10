// ignore_for_file: prefer_const_declarations, curly_braces_in_flow_control_structures, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../logic/quiz_provider.dart';
import '../../../services/auth_provider.dart' show currentUserIdProvider;
import '../../../core/theme/app_colors.dart';

class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(quizSessionProvider(ref.read(currentUserIdProvider)!));
    final total = 10;
    final correct = session.correctCount;
    final percentage = (correct / total) * 100;

    int stars = 1;
    if (percentage >= 90) stars = 3;
    else if (percentage >= 70) stars = 2;

    String message;
    if (percentage >= 90) {
      message = '🎉 Outstanding!';
    } else if (percentage >= 70) {
      message = '👏 Great Job!';
    } else if (percentage >= 50) {
      message = '👍 Good Try!';
    } else {
      message = '💪 Keep Practicing!';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Quiz Complete',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildStars(stars),
            const SizedBox(height: 48),
            _buildScoreCircle(correct, total, percentage),
            const SizedBox(height: 48),
            _buildResultCard(
              'Score',
              '$correct / $total',
              AppColors.primary,
              Icons.emoji_events,
            ),
            const SizedBox(height: 16),
            _buildResultCard(
              'Accuracy',
              '${percentage.toStringAsFixed(0)}%',
              AppColors.accent,
              Icons.trending_up,
            ),
            const SizedBox(height: 16),
            _buildResultCard(
              'XP Earned',
              '+${session.totalXP}',
              AppColors.success,
              Icons.star,
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(quizSessionProvider(ref.read(currentUserIdProvider)!).notifier)
                    .reset();
                context.go('/home');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                ref
                    .read(quizSessionProvider(ref.read(currentUserIdProvider)!).notifier)
                    .reset();
                context.go('/quiz');
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: const BorderSide(color: AppColors.primary, width: 2),
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStars(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Icon(
          Icons.star,
          size: 48,
          color: i < count ? AppColors.accent : AppColors.divider,
        );
      }),
    );
  }

  Widget _buildScoreCircle(int correct, int total, double percentage) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: 14,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage >= 70
                  ? AppColors.success
                  : percentage >= 40
                      ? AppColors.accent
                      : AppColors.error,
            ),
          ),
        ),
        Column(
          children: [
            Text(
              '$correct',
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'out of $total',
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultCard(String label, String value, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
