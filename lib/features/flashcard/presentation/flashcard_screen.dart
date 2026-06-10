// ignore_for_file: unused_import, deprecated_member_use

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../logic/flashcard_provider.dart';
import '../../../core/theme/app_colors.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _knownCount = 0;
  int _unknownCount = 0;

  final List<Map<String, dynamic>> _cards = [
    {'word': 'Serendipity', 'meaning': 'আকস্মিক সৌভাগ্য', 'front': 'Serendipity', 'back': 'আকস্মিক সৌভাগ্য'},
    {'word': 'Ephemeral', 'meaning': 'ক্ষণস্থায়ী', 'front': 'Ephemeral', 'back': 'ক্ষণস্থায়ী'},
    {'word': 'Eloquent', 'meaning': 'বাকপটু', 'front': 'Eloquent', 'back': 'বাকপটু'},
    {'word': 'Resilient', 'meaning': 'সহনশীল', 'front': 'Resilient', 'back': 'সহনশীল'},
    {'word': 'Ubiquitous', 'meaning': 'সর্বব্যাপী', 'front': 'Ubiquitous', 'back': 'সর্বব্যাপী'},
    {'word': 'Pragmatic', 'meaning': 'ব্যবহারিক', 'front': 'Pragmatic', 'back': 'ব্যবহারিক'},
    {'word': 'Ambiguous', 'meaning': 'অস্পষ্ট', 'front': 'Ambiguous', 'back': 'অস্পষ্ট'},
    {'word': 'Benevolent', 'meaning': 'পরোপকারী', 'front': 'Benevolent', 'back': 'পরোপকারী'},
    {'word': 'Cogent', 'meaning': 'যুক্তিসঙ্গত', 'front': 'Cogent', 'back': 'যুক্তিসঙ্গত'},
    {'word': 'Diligent', 'meaning': 'অধ্যাবসায়ী', 'front': 'Diligent', 'back': 'অধ্যাবসায়ী'},
  ];

  @override
  void initState() {
    super.initState();
    _cards.shuffle();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _rotationAnimation = Tween<double>(begin: 0, end: pi).animate(_controller);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void _flipCard() {
    if (_isFlipped) return;
    _controller.forward().then((_) {
      _controller.reverse();
    });
    setState(() => _isFlipped = true);
  }

  void _markAnswer(bool known) {
    if (known) {
      _knownCount++;
    } else {
      _unknownCount++;
    }

    setState(() {
      _currentIndex++;
      _isFlipped = false;
    });

    if (_currentIndex >= _cards.length) {
      _showSummary();
    }
  }

  void _showSummary() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🎉 Session Complete!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryItem('✅ Known', _knownCount, AppColors.success),
                _buildSummaryItem('❌ Unknown', _unknownCount, AppColors.error),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Total: ${_cards.length} cards',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _currentIndex = 0;
                _knownCount = 0;
                _unknownCount = 0;
                _isFlipped = false;
                _cards.shuffle();
              });
            },
            child: const Text(
              '🔄 Replay Unknown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return const Center(child: Text('No flashcards available'));
    }

    final card = _cards[_currentIndex % _cards.length];
    final progress = _currentIndex / _cards.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${_currentIndex + 1} / ${_cards.length}'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 0.8 ? AppColors.success : AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildCounter(),
          const SizedBox(height: 24),
          Expanded(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final angle = _rotationAnimation.value;
                final showFront = angle < pi / 2;
                final scale = _scaleAnimation.value;

                return GestureDetector(
                  onTap: _flipCard,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      transform: Matrix4.identity()..scale(scale),
                      child: Container(
                        decoration: BoxDecoration(
                          color: showFront ? Colors.white : const Color(0xFF0D47A1),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (showFront) ...[
                                  Text(
                                    card['front'] as String,
                                    style: const TextStyle(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 32),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Tap to reveal',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    card['front'] as String,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    card['back'] as String,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          if (_isFlipped) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  '❌ Unknown',
                  AppColors.error,
                  Icons.thumb_down,
                  () => _markAnswer(false),
                ),
                _buildActionButton(
                  '✅ Known',
                  AppColors.success,
                  Icons.thumb_up,
                  () => _markAnswer(true),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildCounter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 18),
              const SizedBox(width: 8),
              Text(
                '$_knownCount',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.cancel, color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              Text(
                '$_unknownCount',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 0,
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Flashcard Mode', style: TextStyle(fontSize: 20)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🃏 Tap card to flip and reveal meaning', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('✅ Mark as Known if you remember it', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('❌ Mark as Unknown if you forgot', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text('🔄 Replay unknown cards at the end', style: TextStyle(fontSize: 14)),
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
