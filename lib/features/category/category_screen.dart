import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/sound.dart';
import '../../data/models.dart';
import '../../widgets/learning_card.dart';
import '../../widgets/wave_header.dart';
import '../quiz/quiz_screen.dart';

/// Bir kategorinin bütün kartları. Eski sürümdeki dört ayrı ekranın yerini
/// alır.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category});

  final LearningCategory category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openQuiz() {
    HapticFeedback.lightImpact();
    Sound.of(context).sfx(Sfx.open);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(category: widget.category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final sound = Sound.of(context);
    final isPicture = category.style == CardStyle.picture;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) sound.sfx(Sfx.back);
      },
      child: Scaffold(
        body: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverToBoxAdapter(
              child: WaveHeader(
                title: category.title,
                subtitle: category.englishTitle,
                gradient: category.gradient,
                scroll: _scroll,
              ),
            ),
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final side = math.max(
                  16.0,
                  (constraints.crossAxisExtent - 960) / 2,
                );
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 8, side, 120),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: isPicture ? 240 : 200,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: isPicture ? 0.82 : 1,
                    ),
                    itemCount: category.items.length,
                    itemBuilder: (context, index) {
                      final item = category.items[index];
                      return LearningCard(
                        key: ValueKey(item.id),
                        item: item,
                        style: category.style,
                        index: index,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          sound.speak(item.audio);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openQuiz,
          backgroundColor: category.gradient.last,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.hearing_rounded, size: 28),
          label: const Text(
            'Dinle ve Bul',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
