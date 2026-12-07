import 'package:material_ui/material_ui.dart';

import 'core/progress.dart';
import 'core/sound.dart';
import 'core/theme.dart';
import 'features/home/home_screen.dart';
import 'features/splash/splash_screen.dart';

class HadiOgrenelimApp extends StatefulWidget {
  const HadiOgrenelimApp({
    super.key,
    required this.player,
    this.progress,
    this.showSplash = true,
  });

  final SoundPlayer player;

  /// Verilmezse skorlar yalnızca bellekte tutulur.
  final ProgressStore? progress;
  final bool showSplash;

  @override
  State<HadiOgrenelimApp> createState() => _HadiOgrenelimAppState();
}

class _HadiOgrenelimAppState extends State<HadiOgrenelimApp> {
  late final ProgressStore _progress =
      widget.progress ?? ProgressStore.memory();

  @override
  void dispose() {
    widget.player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Sound(
      player: widget.player,
      child: Progress(
        store: _progress,
        child: MaterialApp(
          title: 'Hadi Öğrenelim',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: widget.showSplash ? const SplashScreen() : const HomeScreen(),
        ),
      ),
    );
  }
}
