import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'anim/bubbles.dart';
import 'anim/entrance.dart';
import 'anim/motion.dart';

/// Kategori ve oyun ekranlarının üstündeki dalgalı, yıldızlı başlık.
class WaveHeader extends StatefulWidget {
  const WaveHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.gradient,
    this.scroll,
    this.trailing,
    this.height = 250,
  });

  final String title;
  final String subtitle;
  final List<Color> gradient;

  /// Verilirse başlık kaydırmayla birlikte hafifçe yukarı kayar.
  final ScrollController? scroll;
  final Widget? trailing;
  final double height;

  @override
  State<WaveHeader> createState() => _WaveHeaderState();
}

class _WaveHeaderState extends State<WaveHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.ambientOf(context)) {
      if (!_wave.isAnimating) _wave.repeat();
    } else {
      _wave.stop();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final subtitle = widget.subtitle;
    final gradient = widget.gradient;
    final scroll = widget.scroll;
    final trailing = widget.trailing;
    final height = widget.height;
    final topInset = MediaQuery.paddingOf(context).top;
    final titleBlock = Entrance(
      key: ValueKey(title),
      offset: const Offset(0, 0.4),
      scale: 0.6,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: kUiFont,
                fontWeight: FontWeight.w800,
                fontSize: 52,
                height: 1,
                letterSpacing: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );

    return ClipPath(
      clipper: _WaveClipper(_wave),
      child: Container(
        height: height + topInset,
        padding: EdgeInsets.fromLTRB(12, topInset + 8, 12, 56),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: gradient,
          ),
          image: const DecorationImage(
            image: AssetImage('assets/images/bg-stars.png'),
            fit: BoxFit.cover,
            opacity: 0.6,
          ),
        ),
        child: Bubbles(
          count: 8,
          child: Column(
            children: [
              Row(
                children: [const _RoundBackButton(), const Spacer(), ?trailing],
              ),
              Expanded(
                child: Center(
                  child: scroll == null
                      ? titleBlock
                      : ListenableBuilder(
                          listenable: scroll,
                          builder: (context, child) {
                            final offset = scroll.hasClients
                                ? scroll.offset
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(0, -offset.clamp(0, 200) / 4),
                              child: child,
                            );
                          },
                          child: titleBlock,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: 'Geri',
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.25),
        foregroundColor: Colors.white,
        fixedSize: const Size(52, 52),
      ),
      iconSize: 30,
      onPressed: () => Navigator.maybePop(context),
      icon: const Icon(Icons.arrow_back_rounded),
    );
  }
}

/// Alt kenarı kavisli ve hafifçe dalgalanan kırpıcı.
class _WaveClipper extends CustomClipper<Path> {
  _WaveClipper(this.phase) : super(reclip: phase);

  final Animation<double> phase;

  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 60);
    const steps = 40;
    final t = phase.value * 2 * math.pi;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final u = i / steps;
      // Ana kavis (ortası aşağıda) + üstüne binen küçük kayan dalga.
      final arc = 4 * u * (1 - u) * 40;
      final ripple = math.sin(u * 2 * math.pi * 1.5 + t) * 7;
      path.lineTo(x, size.height - 60 + arc + ripple);
    }
    return path
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => oldClipper.phase != phase;
}
