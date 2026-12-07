import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sound.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/anim/bubbles.dart';
import '../../widgets/anim/confetti.dart';
import '../../widgets/anim/entrance.dart';
import '../../widgets/anim/floating.dart';
import '../../widgets/anim/pressable.dart';

/// "Kart Kart": kartlar büyük boy, tek tek kaydırılarak gezilir.
/// Her yeni kartta ses çalar; karta dokununca ters dönüp yazısını gösterir.
class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key, required this.category});

  final LearningCategory category;

  static const autoplayInterval = Duration(milliseconds: 2800);

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final _pages = PageController(viewportFraction: 0.78);
  final _confetti = ConfettiController();
  final Set<int> _flipped = {};
  int _page = 0;
  bool _celebrated = false;
  Timer? _autoplay;
  Timer? _speakTimer;

  List<LearningItem> get _items => widget.category.items;

  @override
  void initState() {
    super.initState();
    _speakTimer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) _speak();
    });
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    _speakTimer?.cancel();
    _pages.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _speak() => Sound.of(context).speak(_items[_page].audio);

  void _onPageChanged(int page) {
    HapticFeedback.selectionClick();
    setState(() => _page = page);
    _speakTimer?.cancel();
    _speakTimer = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _speak();
    });
    if (page == _items.length - 1 && !_celebrated) {
      _celebrated = true;
      _confetti.burst(origin: const Offset(0.5, 0.45));
    }
  }

  void _go(int delta) {
    final target = (_page + delta).clamp(0, _items.length - 1);
    if (target == _page) return;
    _pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleAutoplay() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_autoplay != null) {
        _autoplay!.cancel();
        _autoplay = null;
      } else {
        _autoplay = Timer.periodic(FlashcardScreen.autoplayInterval, (_) {
          if (!mounted) return;
          if (_page >= _items.length - 1) {
            setState(() {
              _autoplay?.cancel();
              _autoplay = null;
            });
          } else {
            _go(1);
          }
        });
      }
    });
  }

  void _flip(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_flipped.remove(index)) _flipped.add(index);
    });
    if (index == _page) _speak();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final sound = Sound.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) sound.sfx(Sfx.back);
      },
      child: Scaffold(
        body: ConfettiLayer(
          controller: _confetti,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: category.gradient,
              ),
            ),
            child: Bubbles(
              child: SafeArea(
                child: Column(
                  children: [
                    _TopBar(
                      title: category.title,
                      counter: '${_page + 1} / ${_items.length}',
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _carousel()),
                    const SizedBox(height: 12),
                    _Dots(count: _items.length, active: _page),
                    const SizedBox(height: 16),
                    _controls(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _carousel() {
    return PageView.builder(
      controller: _pages,
      onPageChanged: _onPageChanged,
      itemCount: _items.length,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _pages,
          builder: (context, child) {
            final page = _pages.hasClients && _pages.position.haveDimensions
                ? _pages.page ?? _page.toDouble()
                : _page.toDouble();
            final delta = (index - page).clamp(-1.0, 1.0);
            // Yandaki kartlar küçülür, solar ve 3B olarak içe döner.
            return Opacity(
              opacity: 1 - delta.abs() * 0.45,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(-delta * 0.55)
                  ..scaleByDouble(
                    1 - delta.abs() * 0.18,
                    1 - delta.abs() * 0.18,
                    1,
                    1,
                  ),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Center(
              child: AspectRatio(
                aspectRatio: 0.78,
                child: _FlipCard(
                  item: _items[index],
                  style: widget.category.style,
                  index: index,
                  flipped: _flipped.contains(index),
                  onTap: () => _flip(index),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _controls() {
    final playing = _autoplay != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Önceki',
          onPressed: _page > 0 ? () => _go(-1) : null,
        ),
        const SizedBox(width: 14),
        _RoundButton(
          icon: Icons.volume_up_rounded,
          tooltip: 'Tekrar dinle',
          big: true,
          onPressed: _speak,
        ),
        const SizedBox(width: 14),
        _RoundButton(
          icon: Icons.chevron_right_rounded,
          tooltip: 'Sonraki',
          onPressed: _page < _items.length - 1 ? () => _go(1) : null,
        ),
        const SizedBox(width: 14),
        _RoundButton(
          icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          tooltip: playing ? 'Durdur' : 'Otomatik oynat',
          highlighted: playing,
          onPressed: _toggleAutoplay,
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.counter});

  final String title;
  final String counter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: 'Geri',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              foregroundColor: Colors.white,
              fixedSize: const Size(52, 52),
            ),
            iconSize: 30,
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: kUiFont,
                fontWeight: FontWeight.w800,
                fontSize: 30,
                color: Colors.white,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(0, -0.6),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Container(
              key: ValueKey(counter),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                counter,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// İki yüzlü kart: ön yüzde resim/harf/renk, arka yüzde kelime.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.item,
    required this.style,
    required this.index,
    required this.flipped,
    required this.onTap,
  });

  final LearningItem item;
  final CardStyle style;
  final int index;
  final bool flipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.semanticLabel,
      excludeSemantics: true,
      child: Pressable(
        scale: 0.96,
        child: GestureDetector(
          onTap: onTap,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: flipped ? 1 : 0),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeInOutBack,
            builder: (context, t, _) {
              final angle = t * math.pi;
              final showBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(math.pi),
                        child: _face(back: true),
                      )
                    : _face(back: false),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _face({required bool back}) {
    final isSwatch = style == CardStyle.swatch;
    final background = !back && isSwatch ? item.color! : Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(36),
        border: background.computeLuminance() > 0.9
            ? Border.all(color: const Color(0xFFE3E0F0), width: 4)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: back ? _back() : _front(),
    );
  }

  Widget _front() {
    final hint = Align(
      alignment: Alignment.bottomRight,
      child: Icon(
        Icons.touch_app_rounded,
        size: 28,
        color:
            (style == CardStyle.swatch && item.color!.computeLuminance() < 0.5)
            ? Colors.white54
            : AppColors.inkSoft.withValues(alpha: 0.5),
      ),
    );
    final content = switch (style) {
      CardStyle.picture => Floating(
        amplitude: 8,
        child: Image.asset(item.image!, fit: BoxFit.contain),
      ),
      CardStyle.glyph => FittedBox(
        child: Floating(
          amplitude: 4,
          child: Text(
            item.label,
            style: TextStyle(
              fontFamily: kDisplayFont,
              fontWeight: FontWeight.w700,
              fontSize: 200,
              color: AppColors.playfulAt(index),
            ),
          ),
        ),
      ),
      CardStyle.swatch => const SizedBox.expand(),
    };
    return Stack(
      children: [
        Positioned.fill(child: content),
        hint,
      ],
    );
  }

  Widget _back() {
    final english = style == CardStyle.glyph ? item.english : item.label;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (style == CardStyle.glyph)
          Text(
            item.label,
            style: TextStyle(
              fontFamily: kDisplayFont,
              fontWeight: FontWeight.w700,
              fontSize: 72,
              color: AppColors.playfulAt(index),
            ),
          ),
        if (style == CardStyle.swatch)
          Container(
            width: 90,
            height: 90,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE3E0F0), width: 4),
            ),
          ),
        if (style == CardStyle.picture)
          SizedBox(height: 110, child: Image.asset(item.image!)),
        if (english != null)
          Entrance(
            key: ValueKey('en-${item.id}'),
            child: FittedBox(
              child: Text(
                english,
                style: const TextStyle(
                  fontFamily: kDisplayFont,
                  fontWeight: FontWeight.w700,
                  fontSize: 56,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        if (item.translation != null)
          Entrance(
            key: ValueKey('tr-${item.id}'),
            delay: const Duration(milliseconds: 120),
            child: Text(
              item.translation!,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.inkSoft,
              ),
            ),
          ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    // Çok kartlı kategorilerde (alfabe) noktalar sığsın diye küçülür.
    final size = count > 12 ? 6.0 : 10.0;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: size * 0.6,
      runSpacing: 4,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            width: i == active ? size * 3 : size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: i == active ? 1 : 0.45),
              borderRadius: BorderRadius.circular(size),
            ),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.big = false,
    this.highlighted = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool big;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final size = big ? 72.0 : 56.0;
    return Pressable(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: onPressed == null ? 0.4 : 1,
        child: IconButton.filled(
          tooltip: tooltip,
          onPressed: onPressed,
          style: IconButton.styleFrom(
            fixedSize: Size(size, size),
            backgroundColor: highlighted
                ? AppColors.star
                : Colors.white.withValues(alpha: big ? 1 : 0.9),
            foregroundColor: AppColors.ink,
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.5),
          ),
          iconSize: big ? 40 : 32,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(icon, key: ValueKey(icon)),
          ),
        ),
      ),
    );
  }
}
