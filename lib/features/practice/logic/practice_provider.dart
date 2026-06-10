// ignore_for_file: unnecessary_overrides, unused_import

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/practice_question_model.dart';
import '../../../core/constants/app_constants.dart';

// ── PRACTICE QUESTIONS PROVIDER ───────────────────────
final practiceQuestionsProvider =
    FutureProvider.family<List<PracticeQuestionModel>, String?>((ref, level) async {
  return ref.read(supabaseServiceProvider).getPracticeQuestions(level: level);
});

// ── PRACTICE SESSION STATE ────────────────────────────
class PracticeSessionState {
  final int currentIndex;
  final int correctCount;
  final int totalXP;
  final bool? lastAnswerCorrect;
  final String lastExplanation;
  final bool isCompleted;

  const PracticeSessionState({
    required this.currentIndex,
    required this.correctCount,
    required this.totalXP,
    this.lastAnswerCorrect,
    this.lastExplanation = '',
    this.isCompleted = false,
  });

  factory PracticeSessionState.initial() => const PracticeSessionState(
    currentIndex: 0,
    correctCount: 0,
    totalXP: 0,
  );

  PracticeSessionState copyWith({
    int? currentIndex,
    int? correctCount,
    int? totalXP,
    bool? lastAnswerCorrect,
    String? lastExplanation,
    bool? isCompleted,
  }) {
    return PracticeSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      totalXP: totalXP ?? this.totalXP,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
      lastExplanation: lastExplanation ?? this.lastExplanation,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

// ── PRACTICE SESSION NOTIFIER ─────────────────────────
class PracticeSessionNotifier extends StateNotifier<PracticeSessionState> {
  final SupabaseService _service;
  final String _userId;

  PracticeSessionNotifier(this._service, this._userId)
      : super(PracticeSessionState.initial());

  void submitAnswer(PracticeQuestionModel question, String answer) {
    final isCorrect = answer.toLowerCase() == question.correctAnswer.toLowerCase();
    final xp = isCorrect ? AppConstants.xpPerCorrect : 0;

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      correctCount: state.correctCount + (isCorrect ? 1 : 0),
      totalXP: state.totalXP + xp,
      lastAnswerCorrect: isCorrect,
      lastExplanation: question.explanation,
    );

    _service.recordPracticeAttempt(
      userId: _userId,
      questionId: question.id,
      userAnswer: answer,
      isCorrect: isCorrect,
      xpGained: xp,
    );
  }

  void completeSession() {
    state = state.copyWith(isCompleted: true);
  }

  void reset() {
    state = PracticeSessionState.initial();
  }

  @override
  void dispose() {
    super.dispose();
  }
}

// ── PRACTICE SESSION PROVIDER ─────────────────────────
final practiceSessionProvider =
    StateNotifierProvider.family<PracticeSessionNotifier, PracticeSessionState, String>(
  (ref, userId) {
    return PracticeSessionNotifier(
      ref.read(supabaseServiceProvider),
      userId,
    );
  },
);
