// ignore_for_file: unused_import, unnecessary_overrides, unused_field

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/vocabulary_model.dart';

// ── FLASHCARD STATE ───────────────────────────────────
class FlashcardSessionState {
  final int currentIndex;
  final int knownCount;
  final int unknownCount;
  final bool isCompleted;
  final List<Map<String, dynamic>> cards;

  const FlashcardSessionState({
    required this.currentIndex,
    required this.knownCount,
    required this.unknownCount,
    this.isCompleted = false,
    required this.cards,
  });

  factory FlashcardSessionState.initial(List<Map<String, dynamic>> cards) =>
      FlashcardSessionState(
        currentIndex: 0,
        knownCount: 0,
        unknownCount: 0,
        cards: cards,
      );

  FlashcardSessionState copyWith({
    int? currentIndex,
    int? knownCount,
    int? unknownCount,
    bool? isCompleted,
    List<Map<String, dynamic>>? cards,
  }) {
    return FlashcardSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      knownCount: knownCount ?? this.knownCount,
      unknownCount: unknownCount ?? this.unknownCount,
      isCompleted: isCompleted ?? this.isCompleted,
      cards: cards ?? this.cards,
    );
  }
}

// ── FLASHCARD NOTIFIER ────────────────────────────────
class FlashcardSessionNotifier
    extends StateNotifier<FlashcardSessionState> {
  final List<Map<String, dynamic>> _initialCards;

  FlashcardSessionNotifier(this._initialCards)
      : super(FlashcardSessionState.initial(_initialCards));

  void markKnown() {
    final newKnown = state.knownCount + 1;
    final newIndex = state.currentIndex + 1;
    final isCompleted = newIndex >= state.cards.length;

    state = state.copyWith(
      currentIndex: newIndex,
      knownCount: newKnown,
      isCompleted: isCompleted,
    );
  }

  void markUnknown() {
    final newUnknown = state.unknownCount + 1;
    final newIndex = state.currentIndex + 1;
    final isCompleted = newIndex >= state.cards.length;

    state = state.copyWith(
      currentIndex: newIndex,
      unknownCount: newUnknown,
      isCompleted: isCompleted,
    );
  }

  void reset() {
    state = FlashcardSessionState.initial(state.cards);
  }

  void replayUnknown() {
    final unknownCards = state.cards.skip(state.currentIndex).toList();
    state = FlashcardSessionState.initial(unknownCards);
  }

  @override
  void dispose() {
    super.dispose();
  }
}

// ── FLASHCARD PROVIDER ────────────────────────────────
final flashcardProvider =
    StateNotifierProvider.family<FlashcardSessionNotifier, FlashcardSessionState, List<Map<String, dynamic>>>(
  (ref, cards) {
    return FlashcardSessionNotifier(cards);
  },
);

// ── LOAD FLASHCARDS PROVIDER ──────────────────────────
final flashcardCardsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) async {
    final vocabulary = await ref.read(supabaseServiceProvider).getAllVocabulary();
    
    return vocabulary.take(10).map((v) {
      return {
        'word': v.word,
        'meaning': v.bangla,
        'front': v.word,
        'back': v.bangla,
      };
    }).toList();
  },
);
