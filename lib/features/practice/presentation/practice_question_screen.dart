// ignore_for_file: deprecated_member_use, invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member, prefer_const_constructors, unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/practice_question_model.dart';
import '../../../services/auth_provider.dart' show currentUserIdProvider;
import '../logic/practice_provider.dart' as practice;
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class PracticeQuestionScreen extends ConsumerStatefulWidget {
  final List<PracticeQuestionModel> questions;

  const PracticeQuestionScreen({super.key, required this.questions});

  @override
  ConsumerState<PracticeQuestionScreen> createState() =>
      _PracticeQuestionScreenState();
}

class _PracticeQuestionScreenState extends ConsumerState<PracticeQuestionScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showFeedback = false;
  bool _isCorrect = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _submitAnswer(String answer) {
    final question = widget.questions[_currentIndex];
    final correct = answer.toLowerCase() == question.correctAnswer.toLowerCase();

    setState(() {
      _showFeedback = true;
      _isCorrect = correct;
    });

    ref.read(practice.practiceSessionProvider(ref.read(currentUserIdProvider)!).notifier)
        .submitAnswer(question, answer);

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentIndex < widget.questions.length - 1) {
        setState(() {
          _currentIndex++;
          _showFeedback = false;
        });
      } else {
        if (mounted) {
          context.push('/practice/result');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final progress = (_currentIndex + 1) / widget.questions.length;
    final session = ref.watch(practice.practiceSessionProvider(ref.read(currentUserIdProvider)!));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Question ${_currentIndex + 1}/${widget.questions.length}'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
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
                                child: Text(
                                  question.type.toUpperCase(),
                                  style: const TextStyle(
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
                            question.question,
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
                      'Choose the correct answer:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...question.options.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final opt = entry.value;
                      final isSelected = _showFeedback &&
                          opt.toLowerCase() ==
                              question.correctAnswer.toLowerCase();
                      final isWrong = _showFeedback &&
                          !_isCorrect &&
                          opt.toLowerCase() ==
                              (ref
                                      .read(
                                          practice.practiceSessionProvider(
                                              ref.read(currentUserIdProvider)!)
                                              .notifier)
                                      .state
                                      .lastAnswerCorrect ==
                                  false
                              ? opt
                              : '');

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OptionButton(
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
                                    ? 'Correct! 🎉 +${AppConstants.xpPerCorrect} XP'
                                    : 'Incorrect ❌\n${question.explanation}',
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
}

class _OptionButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isWrong;
  final VoidCallback? onTap;

  const _OptionButton({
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
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.success),
          ],
        ),
      ),
    );
  }
}
