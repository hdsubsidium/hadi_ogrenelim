import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Arka planda yavaşça yükselen yarı saydam baloncuklar.
class Bubbles extends StatefulWidget {
  const Bubbles({
    super.key,
    this.count = 14,
    this.color = Colors.white,
    this.child,
  });

  final int count;
  final Color color;
  final Widget? child;

  @override
  State<Bubbles> createState() => _BubblesState();
}

class _BubblesState extends State<Bubbles> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );
  late final List<_Bubble> _bubbles = () {
    final random = math.Random(42);
    return List.generate(
      widget.count,
      (_) => _Bubble(
        x: random.nextDouble(),
        start: random.nextDouble(),
        radius: 8 + random.nextDouble() * 26,
        speed: 0.6 + random.nextDouble() * 0.8,
        sway: random.nextDouble() * 2 * math.pi,
      ),
    );
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.ambientOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(_controller, _bubbles, widget.color),
      child: widget.child ?? const SizedBox.expand(),
    );
  }
}

class _Bubble {
  const _Bubble({
    required this.x,
    required this.start,
    required this.radius,
    required this.speed,
    required this.sway,
  });

  final double x;
  final double start;
  final double radius;
  final double speed;
  final double sway;
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.animation, this.bubbles, this.color)
    : super(repaint: animation);

  final Animation<double> animation;
  final List<_Bubble> bubbles;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint();
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final b in bubbles) {
      final progress = (b.start + animation.value * b.speed) % 1.0;
      final y =
          size.height + b.radius - progress * (size.height + b.radius * 2);
      final x =
          b.x * size.width + math.sin(progress * 6 * math.pi + b.sway) * 14;
      final alpha = 0.10 + 0.12 * math.sin(progress * math.pi);
      fill.color = color.withValues(alpha: alpha);
      ring.color = color.withValues(alpha: alpha * 1.8);
      canvas
        ..drawCircle(Offset(x, y), b.radius, fill)
        ..drawCircle(Offset(x, y), b.radius, ring);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) => false;
}
