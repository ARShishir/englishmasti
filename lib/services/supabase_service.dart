import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  // ── AUTH ──────────────────────────────────────────
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);
    if (res.user != null) {
      await _client.from('users').insert({
        'id': res.user!.id,
        'name': name,
        'email': email,
        'avatar': '👤',
        'totalWordsLearned': 0,
        'dailyStreak': 0,
        'accuracy': 0.0,
        'totalXP': 0,
      });
    }
    return res;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async => await _client.auth.signOut();

  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get authStateStream => _client.auth.onAuthStateChange;

  // ── USERS ─────────────────────────────────────────
  Future<UserModel?> getUserProfile(String userId) async {
    final data = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return data == null ? null : UserModel.fromJson(data);
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await _client
        .from('users')
        .update({
          ...data,
          'updatedAt': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  Future<void> incrementXP(String userId, int xp) async {
    await _client.rpc('increment_xp', params: {
      'user_id': userId,
      'xp': xp,
    });
  }

  // ── VOCABULARY ────────────────────────────────────
  Future<List<VocabularyModel>> getAllVocabulary({String? level}) async {
    var query = _client.from('vocabulary').select();
    if (level != null) {
      query = query.eq('level', level);
    }
    final data = await query.order('createdAt', ascending: false);
    return (data as List).map((e) => VocabularyModel.fromJson(e)).toList();
  }

  Future<VocabularyModel?> getVocabularyById(String id) async {
    final data = await _client
        .from('vocabulary')
        .select()
        .eq('id', id)
        .maybeSingle();
    return data == null ? null : VocabularyModel.fromJson(data);
  }

  Future<List<VocabularyModel>> searchVocabulary(String query) async {
    final data = await _client
        .from('vocabulary')
        .select()
        .or(
          'word.ilike.%$query%,meaning.ilike.%$query%,bangla.ilike.%$query%',
        );
    return (data as List).map((e) => VocabularyModel.fromJson(e)).toList();
  }

  // ── PRACTICE QUESTIONS ────────────────────────────
  Future<List<PracticeQuestionModel>> getPracticeQuestions({
    String? level,
    String? type,
  }) async {
    var query = _client.from('practice_questions').select();

    if (level != null) query = query.eq('level', level);
    if (type != null) query = query.eq('type', type);

    final data = await query.limit(30);
    final list = (data as List).map((e) => PracticeQuestionModel.fromJson(e)).toList();
    list.shuffle();
    return list.take(10).toList();
  }

  Future<void> recordPracticeAttempt({
    required String userId,
    required String questionId,
    required String userAnswer,
    required bool isCorrect,
    required int xpGained,
  }) async {
    await _client.from('practice_attempts').insert({
      'userId': userId,
      'questionId': questionId,
      'userAnswer': userAnswer,
      'isCorrect': isCorrect,
      'xpGained': xpGained,
      'attemptedAt': DateTime.now().toIso8601String(),
    });

    if (isCorrect) {
      await incrementXP(userId, xpGained);
    }
  }

  // ── DAILY STREAKS ─────────────────────────────────
  Future<DailyStreakModel?> getDailyStreak(String userId) async {
    final data = await _client
        .from('daily_streaks')
        .select()
        .eq('userId', userId)
        .maybeSingle();
    return data == null ? null : DailyStreakModel.fromJson(data);
  }

  Future<void> updateDailyStreak({
    required String userId,
    required int count,
    required DateTime date,
  }) async {
    final existing = await getDailyStreak(userId);

    if (existing == null) {
      await _client.from('daily_streaks').insert({
        'userId': userId,
        'streakCount': count,
        'lastPracticeDate': date.toIso8601String(),
      });
    } else {
      await _client
          .from('daily_streaks')
          .update({
            'streakCount': count,
            'lastPracticeDate': date.toIso8601String(),
          })
          .eq('userId', userId);
    }

    await updateUserProfile(userId, {'dailyStreak': count});
  }

  // ── USER PROGRESS ─────────────────────────────────
  Future<List<UserProgressModel>> getAllProgress(String userId) async {
    final data = await _client
        .from('user_progress')
        .select()
        .eq('userId', userId);
    return (data as List).map((e) => UserProgressModel.fromJson(e)).toList();
  }

  Future<UserProgressModel?> getUserProgress(
    String userId,
    String vocabId,
  ) async {
    final data = await _client
        .from('user_progress')
        .select()
        .eq('userId', userId)
        .eq('vocabularyId', vocabId)
        .maybeSingle();
    return data == null ? null : UserProgressModel.fromJson(data);
  }

  Future<void> upsertUserProgress({
    required String userId,
    required String vocabId,
    required bool wasCorrect,
  }) async {
    final existing = await _client
        .from('user_progress')
        .select()
        .eq('userId', userId)
        .eq('vocabularyId', vocabId)
        .maybeSingle();

    if (existing == null) {
      await _client.from('user_progress').insert({
        'userId': userId,
        'vocabularyId': vocabId,
        'attempts': 1,
        'correct': wasCorrect ? 1 : 0,
        'mastered': false,
        'lastAttempt': DateTime.now().toIso8601String(),
      });
    } else {
      final attempts = (existing['attempts'] as int) + 1;
      final correct = (existing['correct'] as int) + (wasCorrect ? 1 : 0);
      final mastered = correct >= 3 && (correct / attempts) >= 0.8;

      await _client
          .from('user_progress')
          .update({
            'attempts': attempts,
            'correct': correct,
            'mastered': mastered,
            'lastAttempt': DateTime.now().toIso8601String(),
          })
          .eq('userId', userId)
          .eq('vocabularyId', vocabId);
    }
  }

  // ── FAVORITES ─────────────────────────────────────
  Future<List<UserFavoriteModel>> getFavorites(String userId) async {
    final data = await _client
        .from('user_favorites')
        .select()
        .eq('userId', userId);
    return (data as List).map((e) => UserFavoriteModel.fromJson(e)).toList();
  }

  Future<void> addFavorite({
    required String userId,
    required String vocabId,
  }) async {
    await _client.from('user_favorites').insert({
      'userId': userId,
      'vocabularyId': vocabId,
    });
  }

  Future<void> removeFavorite({
    required String userId,
    required String vocabId,
  }) async {
    await _client
        .from('user_favorites')
        .delete()
        .eq('userId', userId)
        .eq('vocabularyId', vocabId);
  }

  Future<bool> isFavorite({
    required String userId,
    required String vocabId,
  }) async {
    final data = await _client
        .from('user_favorites')
        .select()
        .eq('userId', userId)
        .eq('vocabularyId', vocabId)
        .maybeSingle();
    return data != null;
  }

  // ── QUIZ ──────────────────────────────────────────
  Future<List<QuizResultModel>> getQuizResults(String userId) async {
    final data = await _client
        .from('quiz_results')
        .select()
        .eq('userId', userId)
        .order('completedAt', ascending: false)
        .limit(20);
    return (data as List).map((e) => QuizResultModel.fromJson(e)).toList();
  }

  Future<void> recordQuizResult({
    required String userId,
    required int score,
    required int total,
    required double accuracy,
  }) async {
    await _client.from('quiz_results').insert({
      'userId': userId,
      'score': score,
      'totalQuestions': total,
      'accuracy': accuracy,
      'completedAt': DateTime.now().toIso8601String(),
    });
  }

  // ── PRACTICE ATTEMPTS HISTORY ─────────────────────
  Future<List<PracticeAttemptModel>> getPracticeAttempts(
    String userId,
  ) async {
    final data = await _client
        .from('practice_attempts')
        .select()
        .eq('userId', userId)
        .order('attemptedAt', ascending: false)
        .limit(50);
    return (data as List).map((e) => PracticeAttemptModel.fromJson(e)).toList();
  }
}
