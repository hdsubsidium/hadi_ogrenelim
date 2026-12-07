import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import 'motion.dart';

/// Konfeti patlatmak için kumanda. [ConfettiLayer]'a verilir.
class ConfettiController extends ChangeNotifier {
  final List<_Burst> _pending = [];

  /// [origin], katmanın boyutuna göre kesirli konum (0.5, 0.5 = orta).
  void burst({
    Offset origin = const Offset(0.5, 0.35),
    int count = 70,
    double power = 1,
  }) {
    _pending.add(_Burst(origin, count, power));
    notifyListeners();
  }
}

class _Burst {
  const _Burst(this.origin, this.count, this.power);
  final Offset origin;
  final int count;
  final double power;
}

/// Çocuğunun üstüne konfeti çizen katman. Dokunuşları engellemez.
class ConfettiLayer extends StatefulWidget {
  const ConfettiLayer({
    super.key,
    required this.controller,
    required this.child,
  });

  final ConfettiController controller;
  final Widget child;

  @override
  State<ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<ConfettiLayer>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  final List<_Particle> _particles = [];
  final _repaint = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onBurst);
  }

  @override
  void didUpdateWidget(ConfettiLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onBurst);
      widget.controller.addListener(_onBurst);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onBurst);
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  void _onBurst() {
    final bursts = List.of(widget.controller._pending);
    widget.controller._pending.clear();
    if (Motion.reduced(context) || _size.isEmpty) return;
    for (final burst in bursts) {
      final origin = Offset(
        burst.origin.dx * _size.width,
        burst.origin.dy * _size.height,
      );
      for (var i = 0; i < burst.count; i++) {
        final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * math.pi;
        final speed = (380 + _random.nextDouble() * 520) * burst.power;
        _particles.add(
          _Particle(
            position: origin,
            velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
            color: AppColors.playful[_random.nextInt(AppColors.playful.length)],
            size: 6 + _random.nextDouble() * 7,
            spin: (_random.nextDouble() - 0.5) * 14,
            round: _random.nextDouble() < 0.3,
            life: 1.6 + _random.nextDouble() * 0.9,
          ),
        );
      }
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt <= 0) return;
    for (final p in _particles) {
      p.velocity = Offset(p.velocity.dx * 0.985, p.velocity.dy + 900 * dt);
      p.position += p.velocity * dt;
      p.rotation += p.spin * dt;
      p.age += dt;
    }
    _particles.removeWhere((p) => p.age > p.life);
    _repaint.value++;
    if (_particles.isEmpty) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ConfettiPainter(_particles, _repaint),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Particle {
  _Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.round,
    required this.life,
  });

  Offset position;
  Offset velocity;
  final Color color;
  final double size;
  final double spin;
  final bool round;
  final double life;
  double rotation = 0;
  double age = 0;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, Listenable repaint)
    : super(repaint: repaint);

  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final fade = (1 - (p.age / p.life)).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: math.min(1, fade * 2));
      canvas
        ..save()
        ..translate(p.position.dx, p.position.dy)
        ..rotate(p.rotation);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        // Kâğıt dönüyormuş gibi görünsün diye eni daralıp genişler.
        final w = p.size * (0.35 + 0.65 * math.cos(p.rotation * 2).abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: w,
              height: p.size * 0.6,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
