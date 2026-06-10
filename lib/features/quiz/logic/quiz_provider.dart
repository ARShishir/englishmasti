// ignore_for_file: unused_import

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/practice_question_model.dart';

// ── QUIZ SESSION STATE ─────────────────────────────
class QuizSessionState {
  final int currentIndex;
  final int correctCount;
  final int totalXP;
  final bool isCompleted;
  final String? selectedAnswer;
  final bool? lastAnswerCorrect;

  const QuizSessionState({
    required this.currentIndex,
    required this.correctCount,
    required this.totalXP,
    this.isCompleted = false,
    this.selectedAnswer,
    this.lastAnswerCorrect,
  });

  factory QuizSessionState.initial() => const QuizSessionState(
    currentIndex: 0,
    correctCount: 0,
    totalXP: 0,
  );

  QuizSessionState copyWith({
    int? currentIndex,
    int? correctCount,
    int? totalXP,
    bool? isCompleted,
    String? selectedAnswer,
    bool? lastAnswerCorrect,
  }) {
    return QuizSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      totalXP: totalXP ?? this.totalXP,
      isCompleted: isCompleted ?? this.isCompleted,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
    );
  }
}

// ── QUIZ SESSION NOTIFIER ──────────────────────────
class QuizSessionNotifier extends StateNotifier<QuizSessionState> {
  final SupabaseService _service;
  final String _userId;
  final List<Map<String, dynamic>> _questions;
  Timer? _autoAdvanceTimer;

  QuizSessionNotifier(this._service, this._userId, this._questions)
      : super(QuizSessionState.initial());

  void selectAnswer(String answer) {
    final question = _questions[state.currentIndex];
    final isCorrect = answer.toLowerCase() == question['correctAnswer'].toLowerCase();
    final xpGained = isCorrect ? 10 : 0;

    _autoAdvanceTimer?.cancel();

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      correctCount: state.correctCount + (isCorrect ? 1 : 0),
      totalXP: state.totalXP + xpGained,
      selectedAnswer: answer,
      lastAnswerCorrect: isCorrect,
    );

    _service.recordPracticeAttempt(
      userId: _userId,
      questionId: question['id'] ?? '',
      userAnswer: answer,
      isCorrect: isCorrect,
      xpGained: xpGained,
    );

    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (state.currentIndex >= _questions.length) {
        _completeQuiz();
      }
    });
  }

  void _completeQuiz() {
    final total = _questions.length;
    final correct = state.correctCount;
    final accuracy = total > 0 ? correct / total : 0.0;

    _service.recordQuizResult(
      userId: _userId,
      score: correct,
      total: total,
      accuracy: accuracy,
    );

    state = state.copyWith(isCompleted: true);
  }

  void reset() {
    _autoAdvanceTimer?.cancel();
    state = QuizSessionState.initial();
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }
}

// ── QUIZ SESSION PROVIDER ──────────────────────────
final quizSessionProvider =
    StateNotifierProvider.family<QuizSessionNotifier, QuizSessionState, String>(
  (ref, userId) {
    return QuizSessionNotifier(
      ref.read(supabaseServiceProvider),
      userId,
      [],
    );
  },
);

// ── QUIZ QUESTIONS PROVIDER ────────────────────────
final quizQuestionsProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>(
  (ref, level) async {
    final questions = await ref.read(supabaseServiceProvider).getPracticeQuestions(level: level);
    return questions.take(10).map((q) => {
      'question': q.question,
      'options': q.options,
      'correctAnswer': q.correctAnswer,
    }).toList();
  },
);
