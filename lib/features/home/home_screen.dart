import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/sound.dart';
import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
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
                          child: Image.asset(
                            'assets/images/bg-top.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            semanticLabel: 'Hadi Öğrenelim!',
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
                      for (final category in catalog)
                        CategoryCard(category: category),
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
        onPressed: () => muted.value = !isMuted,
        icon: Icon(
          isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category});

  final LearningCategory category;

  void _open(BuildContext context) {
    HapticFeedback.lightImpact();
    Sound.of(context).sfx(Sfx.open);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CategoryScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return Semantics(
      button: true,
      label: '${category.title}, ${category.englishTitle}',
      excludeSemantics: true,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${category.items.length} kart',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 120, child: _Cover(category: category)),
                ],
              ),
            ),
          ),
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
    // Renk kategorisi: renkli damlalar.
    final dots = category.items.take(6).toList();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final item in dots)
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
      ],
    );
  }
}
