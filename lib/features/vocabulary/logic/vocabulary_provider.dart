// ignore_for_file: unused_import

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/models.dart';

// ── VOCABULARY PROVIDER (ALL) ─────────────────────────
final vocabularyProvider = FutureProvider.family<List<VocabularyModel>, String?>(
  (ref, level) async {
    return ref.read(supabaseServiceProvider).getAllVocabulary(level: level);
  },
);

// ── SEARCH VOCABULARY PROVIDER ────────────────────────
final searchVocabularyProvider = FutureProvider.family<List<VocabularyModel>, String>(
  (ref, query) async {
    if (query.isEmpty) return ref.read(vocabularyProvider(null).future);
    return ref.read(supabaseServiceProvider).searchVocabulary(query);
  },
);

// ── VOCABULARY DETAIL PROVIDER ────────────────────────
final vocabularyDetailProvider = FutureProvider.family<VocabularyModel?, String>(
  (ref, id) async {
    return ref.read(supabaseServiceProvider).getVocabularyById(id);
  },
);

// ── CHECK IF FAVORITE ─────────────────────────────────
final isFavoriteProvider = FutureProvider.family<bool, (String, String)>(
  (ref, input) async {
    final (userId, vocabId) = input;
    return ref.read(supabaseServiceProvider).isFavorite(
      userId: userId,
      vocabId: vocabId,
    );
  },
);

// ── USER FAVORITES PROVIDER ───────────────────────────
final userFavoritesProvider = FutureProvider.family<List<UserFavoriteModel>, String>(
  (ref, userId) async {
    return ref.read(supabaseServiceProvider).getFavorites(userId);
  },
);
