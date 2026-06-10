// ignore_for_file: prefer_final_fields

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'supabase_service.dart';
import '../models/models.dart';

// ── SINGLETONS ────────────────────────────────────────
final supabaseServiceProvider = Provider<SupabaseService>((ref) => SupabaseService());

// ── AUTH PROVIDERS ────────────────────────────────────
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.read(supabaseServiceProvider).authStateStream;
});

final currentUserProvider = Provider<User?>((ref) {
  return Supabase.instance.client.auth.currentUser;
});

final currentUserIdProvider = Provider<String?>((ref) {
  return Supabase.instance.client.auth.currentUser?.id;
});

final userProfileProvider = FutureProvider.family<UserModel?, String>((ref, userId) async {
  if (userId.isEmpty) return null;
  return ref.read(supabaseServiceProvider).getUserProfile(userId);
});

// ── VOCABULARY PROVIDERS ──────────────────────────────
final vocabularyProvider = FutureProvider.family<List<VocabularyModel>, String?>(
  (ref, level) async {
    return ref.read(supabaseServiceProvider).getAllVocabulary(level: level);
  },
);

final searchVocabularyProvider = FutureProvider.family<List<VocabularyModel>, String>(
  (ref, query) async {
    if (query.trim().isEmpty) {
      return ref.read(supabaseServiceProvider).getAllVocabulary();
    }
    return ref.read(supabaseServiceProvider).searchVocabulary(query);
  },
);

final vocabularyDetailProvider = FutureProvider.family<VocabularyModel?, String>(
  (ref, id) async {
    return ref.read(supabaseServiceProvider).getVocabularyById(id);
  },
);

// ── PRACTICE QUESTIONS PROVIDER ───────────────────────
final practiceQuestionsProvider = FutureProvider.family<List<PracticeQuestionModel>, String?>(
  (ref, level) async {
    return ref.read(supabaseServiceProvider).getPracticeQuestions(level: level);
  },
);

// ── PRACTICE SESSION (StateNotifier) ──────────────────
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

class PracticeSessionNotifier extends StateNotifier<PracticeSessionState> {
  final SupabaseService _service;
  final String _userId;
  final List<PracticeQuestionModel> _questions;
  Timer? _autoAdvanceTimer;

  PracticeSessionNotifier(this._service, this._userId, this._questions)
      : super(PracticeSessionState.initial());

  void submitAnswer(PracticeQuestionModel question, String answer) {
    final isCorrect = answer.trim().toLowerCase() ==
        question.correctAnswer.trim().toLowerCase();
    final xp = isCorrect ? 10 : 0;

    _autoAdvanceTimer?.cancel();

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

    // Auto-advance after 1.5 seconds
    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (state.currentIndex >= _questions.length) {
        _completeSession();
      }
    });
  }

  void _completeSession() {
    state = state.copyWith(isCompleted: true);
  }

  void nextQuestion() {
    _autoAdvanceTimer?.cancel();
    if (state.currentIndex >= _questions.length) {
      _completeSession();
    }
  }

  void reset() {
    _autoAdvanceTimer?.cancel();
    state = PracticeSessionState.initial();
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }
}

final practiceSessionProvider = StateNotifierProvider.family<
    PracticeSessionNotifier, PracticeSessionState, String>((ref, userId) {
  return PracticeSessionNotifier(
    ref.read(supabaseServiceProvider),
    userId,
    [],
  );
});

// ── DAILY STREAK PROVIDER ─────────────────────────────
final dailyStreakProvider = FutureProvider.family<DailyStreakModel?, String>((ref, userId) async {
  return ref.read(supabaseServiceProvider).getDailyStreak(userId);
});

// ── USER PROGRESS PROVIDERS ───────────────────────────
final userProgressProvider = FutureProvider.family<UserProgressModel?, (String, String)>(
  (ref, input) async {
    final (userId, vocabId) = input;
    return ref.read(supabaseServiceProvider).getUserProgress(userId, vocabId);
  },
);

final userAllProgressProvider = FutureProvider.family<List<UserProgressModel>, String>(
  (ref, userId) async {
    return ref.read(supabaseServiceProvider).getAllProgress(userId);
  },
);

// ── FAVORITES PROVIDER ────────────────────────────────
final userFavoritesProvider = FutureProvider.family<List<UserFavoriteModel>, String>(
  (ref, userId) async {
    return ref.read(supabaseServiceProvider).getFavorites(userId);
  },
);

final isFavoriteProvider = FutureProvider.family<bool, (String, String)>(
  (ref, input) async {
    final (userId, vocabId) = input;
    return ref.read(supabaseServiceProvider).isFavorite(
      userId: userId,
      vocabId: vocabId,
    );
  },
);

// ── QUIZ PROVIDERS ────────────────────────────────────
final quizResultsProvider = FutureProvider.family<List<QuizResultModel>, String>(
  (ref, userId) async {
    return ref.read(supabaseServiceProvider).getQuizResults(userId);
  },
);

final quizSessionProvider = StateNotifierProvider.family<QuizSessionNotifier, QuizSessionState, String>(
  (ref, userId) {
    return QuizSessionNotifier(ref.read(supabaseServiceProvider), userId);
  },
);

class QuizSessionState {
  final int currentIndex;
  final int correctCount;
  final bool isCompleted;
  final String? selectedAnswer;
  final bool? lastAnswerCorrect;

  const QuizSessionState({
    required this.currentIndex,
    required this.correctCount,
    this.isCompleted = false,
    this.selectedAnswer,
    this.lastAnswerCorrect,
  });

  factory QuizSessionState.initial() => const QuizSessionState(
    currentIndex: 0,
    correctCount: 0,
  );

  QuizSessionState copyWith({
    int? currentIndex,
    int? correctCount,
    bool? isCompleted,
    String? selectedAnswer,
    bool? lastAnswerCorrect,
  }) {
    return QuizSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      isCompleted: isCompleted ?? this.isCompleted,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      lastAnswerCorrect: lastAnswerCorrect ?? this.lastAnswerCorrect,
    );
  }
}

class QuizSessionNotifier extends StateNotifier<QuizSessionState> {
  final SupabaseService _service;
  final String _userId;
  late List<PracticeQuestionModel> _questions = [];
  Timer? _autoAdvanceTimer;

  QuizSessionNotifier(this._service, this._userId)
      : super(QuizSessionState.initial());

  void selectAnswer(String answer) {
    final question = _questions[state.currentIndex];
    final isCorrect = answer.trim().toLowerCase() ==
        question.correctAnswer.trim().toLowerCase();

    _autoAdvanceTimer?.cancel();

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      correctCount: state.correctCount + (isCorrect ? 1 : 0),
      selectedAnswer: answer,
      lastAnswerCorrect: isCorrect,
    );

    _service.recordPracticeAttempt(
      userId: _userId,
      questionId: question.id,
      userAnswer: answer,
      isCorrect: isCorrect,
      xpGained: isCorrect ? 10 : 0,
    );

    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (state.currentIndex >= _questions.length) {
        _completeQuiz();
      } else {
        state = state.copyWith(selectedAnswer: null, lastAnswerCorrect: null);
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

// ── PRACTICE ATTEMPTS HISTORY ─────────────────────────
final practiceAttemptsProvider = FutureProvider.family<List<PracticeAttemptModel>, String>(
  (ref, userId) async {
    return ref.read(supabaseServiceProvider).getPracticeAttempts(userId);
  },
);

// ── ONBOARDING STATE ──────────────────────────────────
final onboardingProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboardingDone') ?? false;
});

final setOnboardingDoneProvider = Provider.family<Future<void>, bool>((ref, value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('onboardingDone', value);
});
