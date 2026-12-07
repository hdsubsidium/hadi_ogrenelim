import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/progress.dart';
import '../../core/sound.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../widgets/anim/entrance.dart';
import '../../widgets/anim/floating.dart';
import '../../widgets/anim/pressable.dart';
import '../category/category_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Üstteki resmin zemini beyaz; sayfa da beyaz olsun ki kutu gibi durmasın.
      backgroundColor: Colors.white,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg-bottom.png'),
            alignment: Alignment.bottomCenter,
            fit: BoxFit.fitWidth,
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        // Resmin alt kısmı boş; yalnızca üst %60'ı göster.
                        child: AspectRatio(
                          aspectRatio: 5 / 3,
                          child: Entrance(
                            offset: const Offset(0, -0.2),
                            child: Floating(
                              amplitude: 5,
                              tilt: 0.01,
                              period: const Duration(milliseconds: 4000),
                              child: Image.asset(
                                'assets/images/bg-top.png',
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                semanticLabel: 'Hadi Öğrenelim!',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(top: 8, right: 8, child: _MuteButton()),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Entrance(
                delay: Duration(milliseconds: 150),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: Text(
                    'Bugün ne öğrenelim?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kUiFont,
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                    ),
                  ),
                ),
              ),
            ),
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final side = math.max(
                  20.0,
                  (constraints.crossAxisExtent - 900) / 2,
                );
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 8, side, 48),
                  sliver: SliverGrid.list(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 440,
                          mainAxisExtent: 160,
                          mainAxisSpacing: 18,
                          crossAxisSpacing: 18,
                        ),
                    children: [
                      for (final (index, category) in catalog.indexed)
                        Entrance(
                          delay: Duration(milliseconds: 250 + index * 110),
                          offset: Offset(index.isEven ? -0.3 : 0.3, 0.1),
                          child: CategoryCard(
                            category: category,
                            floatPhase: index * 0.27,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MuteButton extends StatelessWidget {
  const _MuteButton();

  @override
  Widget build(BuildContext context) {
    final muted = Sound.of(context).muted;
    return ValueListenableBuilder(
      valueListenable: muted,
      builder: (context, isMuted, _) => IconButton.filledTonal(
        tooltip: isMuted ? 'Sesi aç' : 'Sesi kapat',
        iconSize: 28,
        onPressed: () {
          HapticFeedback.selectionClick();
          muted.value = !isMuted;
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => RotationTransition(
            turns: Tween(begin: -0.25, end: 0.0).animate(animation),
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: Icon(
            isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            key: ValueKey(isMuted),
          ),
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, this.floatPhase = 0});

  final LearningCategory category;
  final double floatPhase;

  void _open(BuildContext context) {
    HapticFeedback.lightImpact();
    Sound.of(context).sfx(Sfx.open);
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => CategoryScreen(category: category),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn,
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    final best = Progress.of(context).bestFor(category.id);
    return Semantics(
      button: true,
      label: '${category.title}, ${category.englishTitle}',
      excludeSemantics: true,
      child: Pressable(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: category.gradient,
            ),
            boxShadow: [
              BoxShadow(
                color: category.gradient.last.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _open(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              category.title,
                              style: const TextStyle(
                                fontFamily: kUiFont,
                                fontWeight: FontWeight.w800,
                                fontSize: 38,
                                height: 1.1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            category.englishTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _Pill(text: '${category.items.length} kart'),
                              if (best != null && best > 0)
                                _Pill(
                                  icon: Icons.star_rounded,
                                  text: '$best',
                                  key: ValueKey('best-$best'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: Floating(
                        phase: floatPhase,
                        child: _Cover(category: category),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Entrance(
      scale: 0.3,
      offset: Offset.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.star, size: 18),
              const SizedBox(width: 2),
            ],
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kategori kartının sağındaki küçük önizleme.
class _Cover extends StatelessWidget {
  const _Cover({required this.category});

  final LearningCategory category;

  @override
  Widget build(BuildContext context) {
    if (category.coverImage != null) {
      return Image.asset(category.coverImage!, fit: BoxFit.contain);
    }
    if (category.coverText != null) {
      return FittedBox(
        child: Text(
          category.coverText!,
          style: TextStyle(
            fontFamily: kDisplayFont,
            fontWeight: FontWeight.w700,
            fontSize: 64,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      );
    }
    // Renk kategorisi: sırayla zıplayan renkli damlalar.
    final dots = category.items.take(6).toList();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, item) in dots.indexed)
          Floating(
            amplitude: 3,
            tilt: 0,
            period: const Duration(milliseconds: 1400),
            phase: i / dots.length,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: item.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
      ],
    );
  }
}
