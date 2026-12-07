import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Harfleri tek tek yukarıdan düşürüp zıplatan, sonra dalga gibi oynatan yazı.
class BouncyText extends StatefulWidget {
  const BouncyText(
    this.text, {
    super.key,
    required this.style,
    this.letterDelay = const Duration(milliseconds: 70),
    this.wave = true,
  });

  final String text;
  final TextStyle style;
  final Duration letterDelay;

  /// Harfler indikten sonra hafif dalgalanma devam etsin mi.
  final bool wave;

  @override
  State<BouncyText> createState() => _BouncyTextState();
}

class _BouncyTextState extends State<BouncyText> with TickerProviderStateMixin {
  static const _drop = Duration(milliseconds: 700);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: _drop + widget.letterDelay * widget.text.characters.length,
  );
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _intro.value = 1;
      return;
    }
    if (!_intro.isAnimating && !_intro.isCompleted) {
      _intro.forward().whenComplete(() {
        if (mounted && widget.wave && Motion.ambientOf(context)) {
          _wave.repeat();
        }
      });
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letters = widget.text.characters.toList();
    final total = _intro.duration!.inMilliseconds;
    final step = widget.letterDelay.inMilliseconds / total;
    final dropSpan = _drop.inMilliseconds / total;

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, _wave]),
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, letter) in letters.indexed)
                _letter(letter, i, letters.length, step, dropSpan),
            ],
          );
        },
      ),
    );
  }

  Widget _letter(String letter, int i, int count, double step, double span) {
    final start = i * step;
    final local = ((_intro.value - start) / span).clamp(0.0, 1.0);
    final drop = Curves.elasticOut.transform(local);
    final waveY = _wave.isAnimating
        ? math.sin((_wave.value * 2 * math.pi) - i * 0.5) * 4
        : 0.0;
    return Opacity(
      opacity: local == 0 ? 0 : 1,
      child: Transform.translate(
        offset: Offset(0, -60 * (1 - drop) + waveY),
        child: Transform.rotate(
          angle: (1 - drop) * (i.isEven ? 0.4 : -0.4),
          child: Text(letter, style: widget.style),
        ),
      ),
    );
  }
}
