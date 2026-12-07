import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Çocuğunu yavaşça yukarı aşağı süzdürür ve hafifçe sallar.
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 6,
    this.tilt = 0.04,
    this.period = const Duration(milliseconds: 2600),
    this.phase = 0,
  });

  final Widget child;

  /// Piksel cinsinden yukarı-aşağı hareket.
  final double amplitude;

  /// Radyan cinsinden sallanma.
  final double tilt;
  final Duration period;

  /// 0–1 arası; yan yana öğelerin aynı anda hareket etmemesi için.
  final double phase;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = (_controller.value + widget.phase) * 2 * math.pi;
        return Transform.translate(
          offset: Offset(0, math.sin(angle) * widget.amplitude),
          child: Transform.rotate(
            angle: math.cos(angle) * widget.tilt,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
