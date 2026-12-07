import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/progress.dart';
import 'core/sound.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final progress = await ProgressStore.load();
  runApp(HadiOgrenelimApp(player: JustAudioSoundPlayer(), progress: progress));
}
