import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/sound.dart';
import '../../data/models.dart';
import '../../widgets/anim/entrance.dart';
import '../../widgets/anim/pressable.dart';
import '../../widgets/learning_card.dart';
import '../../widgets/wave_header.dart';
import '../flashcards/flashcard_screen.dart';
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

  void _open(Widget screen) {
    HapticFeedback.lightImpact();
    Sound.of(context).sfx(Sfx.open);
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
          child: child,
        ),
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
                      return Entrance(
                        key: ValueKey(item.id),
                        delay: Entrance.stagger(index),
                        child: LearningCard(
                          item: item,
                          style: category.style,
                          index: index,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            sound.speak(item.audio);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Entrance(
          delay: const Duration(milliseconds: 400),
          offset: const Offset(0, 1.5),
          child: Wrap(
            spacing: 12,
            alignment: WrapAlignment.center,
            children: [
              _ActionButton(
                icon: Icons.style_rounded,
                label: 'Kart Kart',
                color: category.gradient.first,
                onPressed: () => _open(FlashcardScreen(category: category)),
              ),
              _ActionButton(
                icon: Icons.hearing_rounded,
                label: 'Dinle ve Bul',
                color: category.gradient.last,
                onPressed: () => _open(QuizScreen(category: category)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: FloatingActionButton.extended(
        heroTag: label,
        onPressed: onPressed,
        backgroundColor: color,
        foregroundColor: Colors.white,
        icon: Icon(icon, size: 26),
        label: Text(
          label,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
