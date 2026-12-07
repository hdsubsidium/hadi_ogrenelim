import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Kategori ve oyun ekranlarının üstündeki dalgalı, yıldızlı başlık.
class WaveHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final titleBlock = FittedBox(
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
    );

    return ClipPath(
      clipper: const _WaveClipper(),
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
                        listenable: scroll!,
                        builder: (context, child) {
                          final offset = scroll!.hasClients
                              ? scroll!.offset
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

class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 60)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 20,
        size.width,
        size.height - 60,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}
