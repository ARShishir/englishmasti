// ignore_for_file: sort_child_properties_last, deprecated_member_use, unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../services/auth_provider.dart';
import '../../../services/supabase_service.dart';
import '../../../models/vocabulary_model.dart';
import '../../../models/user_favorite_model.dart';
import '../../../core/theme/app_colors.dart';

class VocabularyDetailScreen extends ConsumerStatefulWidget {
  final String id;

  const VocabularyDetailScreen({super.key, required this.id});

  @override
  ConsumerState<VocabularyDetailScreen> createState() =>
      _VocabularyDetailScreenState();
}

class _VocabularyDetailScreenState
    extends ConsumerState<VocabularyDetailScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final wordAsync = ref.watch(
      FutureProvider.family<VocabularyModel?, String>((ref, id) async {
        return ref.read(supabaseServiceProvider).getVocabularyById(id);
      })(widget.id),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Word Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: _isFavorite ? AppColors.error : AppColors.textSecondary,
            ),
            onPressed: () async {
              final userId = ref.read(currentUserIdProvider);
              if (userId == null) return;

              if (_isFavorite) {
                await ref
                    .read(supabaseServiceProvider)
                    .removeFavorite(userId: userId, vocabId: widget.id);
              } else {
                await ref
                    .read(supabaseServiceProvider)
                    .addFavorite(userId: userId, vocabId: widget.id);
              }
              setState(() => _isFavorite = !_isFavorite);
            },
          ),
        ],
      ),
      body: wordAsync.when(
        data: (word) {
          if (word == null) {
            return const Center(
              child: Text(
                'Word not found',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        word.word,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        word.partOfSpeech.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        word.bangla,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection('📖 Meaning', word.meaning),
                const SizedBox(height: 16),
                _buildSection('🔄 Synonyms', word.synonyms.join(', ')),
                const SizedBox(height: 16),
                _buildSection('📝 Examples', word.examples.join('\n• ')),
                const SizedBox(height: 24),
                _buildSection('🏷️ Level', word.level),
                const SizedBox(height: 24),
                _buildSection('📅 Created', word.createdAt.toString().split(' ')[0]),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: const TextStyle(color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
