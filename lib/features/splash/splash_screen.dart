import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/sound.dart';
import '../../core/theme.dart';
import '../../widgets/anim/bouncy_text.dart';
import '../../widgets/anim/bubbles.dart';
import '../../widgets/anim/floating.dart';
import '../home/home_screen.dart';

/// Açılış ekranı. Kısa bir animasyondan sonra ana sayfaya geçer;
/// dokunarak atlanabilir.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const duration = Duration(milliseconds: 3000);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final Animation<double> _logo = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.elasticOut),
  );
  late final Animation<double> _subtitle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.7, 1, curve: Curves.easeOut),
  );

  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(SplashScreen.duration, _goHome);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Sound.of(context).sfx(Sfx.intro);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    if (!mounted || _left) return;
    _left = true;
    _timer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) {
          // Ana sayfa ortadan büyüyen bir daireyle açılır.
          return AnimatedBuilder(
            animation: animation,
            builder: (context, child) => ClipPath(
              clipper: _CircleReveal(
                Curves.easeInOutCubic.transform(animation.value),
              ),
              child: child,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goHome,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8C6CF0), AppColors.primary],
            ),
            image: DecorationImage(
              image: AssetImage('assets/images/bg-stars.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Bubbles(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _logo,
                    builder: (context, child) => Transform.rotate(
                      angle: (1 - _logo.value) * -math.pi,
                      child: Transform.scale(scale: _logo.value, child: child),
                    ),
                    child: Floating(
                      amplitude: 8,
                      tilt: 0.05,
                      child: Container(
                        width: 180,
                        height: 180,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 40,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        child: Image.asset('assets/images/logo.png'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  const FittedBox(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: BouncyText(
                        'Hadi Öğrenelim!',
                        style: TextStyle(
                          fontFamily: kUiFont,
                          fontWeight: FontWeight.w800,
                          fontSize: 46,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0x55000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FadeTransition(
                    opacity: _subtitle,
                    child: const Text(
                      'Öğrenmeye hoş geldin',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleReveal extends CustomClipper<Path> {
  const _CircleReveal(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final radius = size.longestSide * progress;
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(_CircleReveal oldClipper) =>
      oldClipper.progress != progress;
}
