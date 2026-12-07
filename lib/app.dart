import 'package:material_ui/material_ui.dart';

import 'core/sound.dart';
import 'core/theme.dart';
import 'features/home/home_screen.dart';
import 'features/splash/splash_screen.dart';

class HadiOgrenelimApp extends StatefulWidget {
  const HadiOgrenelimApp({
    super.key,
    required this.player,
    this.showSplash = true,
  });

  final SoundPlayer player;
  final bool showSplash;

  @override
  State<HadiOgrenelimApp> createState() => _HadiOgrenelimAppState();
}

class _HadiOgrenelimAppState extends State<HadiOgrenelimApp> {
  @override
  void dispose() {
    widget.player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Sound(
      player: widget.player,
      child: MaterialApp(
        title: 'Hadi Öğrenelim',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: widget.showSplash ? const SplashScreen() : const HomeScreen(),
      ),
    );
  }
}
