import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Çocuğunu ilk çizildiğinde aşağıdan zıplayarak getirir.
/// [delay] ile listelerde sırayla (kademeli) belirme yapılır.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 550),
    this.offset = const Offset(0, 0.25),
    this.scale = 0.85,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Başlangıç kayması, çocuğun boyutuna göre (0.25 = boyunun dörtte biri).
  final Offset offset;
  final double scale;

  /// Liste öğeleri için kademeli gecikme; çok uzun listelerde üst sınır var.
  static Duration stagger(int index, {int stepMs = 45, int maxMs = 600}) =>
      Duration(milliseconds: (index * stepMs).clamp(0, maxMs));

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer ??= Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: _controller.value.clamp(0, 1),
          child: FractionalTranslation(
            translation: widget.offset * (1 - t),
            child: Transform.scale(
              scale: widget.scale + (1 - widget.scale) * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
