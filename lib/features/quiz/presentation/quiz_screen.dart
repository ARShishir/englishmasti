// ignore_for_file: prefer_final_fields, unused_field, unused_local_variable, invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member, deprecated_member_use, prefer_const_constructors, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../logic/quiz_provider.dart' as quiz;
import '../../../services/auth_provider.dart';
import '../../../core/theme/app_colors.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _currentIndex = 0;
  int _correctCount = 0;
  bool _showFeedback = false;
  bool _isCorrect = false;
  List<Map<String, dynamic>> _questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final questions = await ref.read(supabaseServiceProvider).getPracticeQuestions();
    setState(() {
      _questions = questions.take(10).map((q) => {
        'question': q.question,
        'options': q.options,
        'correctAnswer': q.correctAnswer,
      }).toList();
    });
  }

  void _submitAnswer(String answer) {
    if (_showFeedback) return;

    final question = _questions[_currentIndex];
    final correct = answer.toLowerCase() == question['correctAnswer'].toLowerCase();

    setState(() {
      _showFeedback = true;
      _isCorrect = correct;
    });

    ref.read(quiz.quizSessionProvider(ref.read(currentUserIdProvider)!).notifier)
        .selectAnswer(answer);

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _showFeedback = false;
          _isCorrect = false;
        });
      } else {
        if (mounted) {
          context.push('/quiz/result');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;
    final session = ref.watch(quiz.quizSessionProvider(ref.read(currentUserIdProvider)!));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Quiz ${_currentIndex + 1}/${_questions.length}'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(
                _isCorrect ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'QUIZ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (session.isCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    '✅ Completed',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            question['question'] as String,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Select the correct answer:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...(question['options'] as List<String>).asMap().entries.map((entry) {
                      final idx = entry.key;
                      final opt = entry.value;
                      final isSelected = _showFeedback &&
                          opt.toLowerCase() ==
                              question['correctAnswer'].toLowerCase();
                      final isWrong = _showFeedback &&
                          !_isCorrect &&
                          opt.toLowerCase() ==
                              (ref
                                      .read(
                                          quiz.quizSessionProvider(
                                              ref.read(currentUserIdProvider)!)
                                              .notifier)
                                      .state
                                      .selectedAnswer
                                      ?.toLowerCase() ??
                                  '');

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QuizOptionButton(
                          text: opt,
                          isSelected: isSelected,
                          isWrong: isWrong,
                          onTap: !_showFeedback ? () => _submitAnswer(opt) : null,
                        ),
                      );
                    }),
                    if (_showFeedback) ...[
                      const SizedBox(height: 24),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _isCorrect
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isCorrect ? AppColors.success : AppColors.error,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isCorrect ? Icons.check_circle : Icons.cancel,
                              color: _isCorrect ? AppColors.success : AppColors.error,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _isCorrect
                                    ? 'Correct! 🎉 +10 XP'
                                    : 'Incorrect ❌\n${question['correctAnswer']}',
                                style: TextStyle(
                                  color: _isCorrect
                                      ? AppColors.success
                                      : AppColors.error,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Quiz Mode',
          style: TextStyle(fontSize: 20),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📝 10 random questions', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('✅ +10 XP for each correct answer', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('⏱️ Auto-advance after 1.5 seconds', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('⭐ Get 3 stars for 90%+ accuracy', style: TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}

class _QuizOptionButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isWrong;
  final VoidCallback? onTap;

  const _QuizOptionButton({
    required this.text,
    this.isSelected = false,
    this.isWrong = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    Color borderColor;

    if (isSelected) {
      bgColor = AppColors.success.withOpacity(0.1);
      textColor = AppColors.success;
      borderColor = AppColors.success;
    } else if (isWrong) {
      bgColor = AppColors.error.withOpacity(0.1);
      textColor = AppColors.error;
      borderColor = AppColors.error;
    } else {
      bgColor = Colors.white;
      textColor = AppColors.textPrimary;
      borderColor = AppColors.divider;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: borderColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  text[0].toUpperCase(),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.success),
          ],
        ),
      ),
    );
  }
}
