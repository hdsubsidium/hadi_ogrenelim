import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/models.dart';
import 'anim/entrance.dart';
import 'anim/motion.dart';

/// Oyunda bir kartın durumu.
enum CardFeedback { none, correct, wrong }

/// Harf, sayı, renk ya da hayvan kartı. Dokununca zıplar.
class LearningCard extends StatefulWidget {
  const LearningCard({
    super.key,
    required this.item,
    required this.style,
    required this.index,
    required this.onTap,
    this.showLabel = true,
    this.feedback = CardFeedback.none,
  });

  final LearningItem item;
  final CardStyle style;

  /// Harf/rakam renklerini sırayla seçmek için.
  final int index;
  final VoidCallback onTap;

  /// Oyunda cevabı ele vermemek için resim ve renk kartlarında yazı gizlenir.
  final bool showLabel;
  final CardFeedback feedback;

  @override
  State<LearningCard> createState() => _LearningCardState();
}

class _LearningCardState extends State<LearningCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// Dokununca karttan dışarı yayılan "ses dalgası" halkaları.
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  late final Animation<double> _bounce = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 0.9), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.08), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 40),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void didUpdateWidget(LearningCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedback != oldWidget.feedback &&
        widget.feedback != CardFeedback.none) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    if (widget.feedback == CardFeedback.none && !Motion.reduced(context)) {
      _ripple.forward(from: 0);
    }
    widget.onTap();
  }

  Color get _accent => switch (widget.style) {
    CardStyle.glyph => AppColors.playfulAt(widget.index),
    CardStyle.swatch =>
      widget.item.color!.computeLuminance() > 0.9
          ? AppColors.primary
          : widget.item.color!,
    CardStyle.picture => AppColors.primary,
  };

  Color get _background => switch (widget.style) {
    CardStyle.swatch => widget.item.color ?? AppColors.surface,
    _ => AppColors.surface,
  };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    final borderColor = switch (widget.feedback) {
      CardFeedback.correct => AppColors.success,
      CardFeedback.wrong => Theme.of(context).colorScheme.error,
      CardFeedback.none =>
        _background.computeLuminance() > 0.9
            ? const Color(0xFFE3E0F0)
            : Colors.transparent,
    };

    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: _background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor, width: 4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _handleTap,
          child: Padding(padding: const EdgeInsets.all(10), child: _content()),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: widget.showLabel ? widget.item.semanticLabel : null,
      excludeSemantics: widget.showLabel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final shake = widget.feedback == CardFeedback.wrong
              ? math.sin(_controller.value * math.pi * 6) * 8
              : 0.0;
          final scale = widget.feedback == CardFeedback.wrong
              ? 1.0
              : _bounce.value;
          // Resimli kartlar (hayvanlar) dokununca kıpır kıpır sallanır.
          final t = _controller.value;
          final wiggle =
              widget.style == CardStyle.picture &&
                  widget.feedback != CardFeedback.wrong
              ? math.sin(t * math.pi * 4) * 0.07 * (1 - t)
              : 0.0;
          return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.rotate(
              angle: wiggle,
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _RipplePainter(_ripple, _accent)),
              ),
            ),
            card,
            if (widget.feedback == CardFeedback.correct)
              const Positioned(
                top: 6,
                right: 6,
                child: Entrance(
                  scale: 0,
                  offset: Offset.zero,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.success,
                    child: Icon(Icons.check_rounded, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    final item = widget.item;
    return switch (widget.style) {
      CardStyle.glyph => _GlyphContent(
        item: item,
        color: AppColors.playfulAt(widget.index),
        showCaption: widget.showLabel,
      ),
      CardStyle.swatch =>
        widget.showLabel
            ? _Caption(
                title: item.label,
                subtitle: item.translation,
                color: item.color!.computeLuminance() > 0.5
                    ? AppColors.ink
                    : Colors.white,
                big: true,
              )
            : const SizedBox.expand(),
      CardStyle.picture => Column(
        children: [
          Expanded(
            child: Image.asset(
              item.image!,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          if (widget.showLabel) ...[
            const SizedBox(height: 6),
            _Caption(title: item.label, subtitle: item.translation),
          ],
        ],
      ),
    };
  }
}

class _GlyphContent extends StatelessWidget {
  const _GlyphContent({
    required this.item,
    required this.color,
    required this.showCaption,
  });

  final LearningItem item;
  final Color color;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    final hasCaption =
        showCaption && (item.english != null || item.translation != null);
    return Column(
      children: [
        Expanded(
          child: FittedBox(
            child: Text(
              item.label,
              style: TextStyle(
                fontFamily: kDisplayFont,
                fontWeight: FontWeight.w700,
                fontSize: 120,
                height: 1.05,
                color: color,
              ),
            ),
          ),
        ),
        if (hasCaption)
          _Caption(title: item.english ?? '', subtitle: item.translation),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({
    required this.title,
    this.subtitle,
    this.color = AppColors.ink,
    this.big = false,
  });

  final String title;
  final String? subtitle;
  final Color color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: kDisplayFont,
                fontWeight: FontWeight.w700,
                fontSize: big ? 34 : 22,
                color: color,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: big ? 18 : 14,
                  fontWeight: FontWeight.w600,
                  color: color.withValues(alpha: 0.75),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartın kenarından dışarı doğru büyüyüp silinen iki halka.
class _RipplePainter extends CustomPainter {
  _RipplePainter(this.animation, this.color) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!animation.isAnimating) return;
    final paint = Paint()..style = PaintingStyle.stroke;
    for (final delay in [0.0, 0.3]) {
      final t = ((animation.value - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t == 0) continue;
      final grow = Curves.easeOut.transform(t) * 22;
      paint
        ..strokeWidth = 5 * (1 - t) + 1
        ..color = color.withValues(alpha: 0.55 * (1 - t));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).inflate(grow),
          Radius.circular(24 + grow),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.color != color;
}
