import 'package:flutter/widgets.dart';
import 'package:hadi_ogrenelim/core/sound.dart';

/// Ses çalmak yerine istekleri kaydeden sahte oynatıcı.
class FakeSoundPlayer implements SoundPlayer {
  final List<String> spoken = [];
  final List<Sfx> effects = [];

  @override
  final ValueNotifier<bool> muted = ValueNotifier(false);

  @override
  Future<void> speak(String asset) async {
    if (!muted.value) spoken.add(asset);
  }

  @override
  Future<void> sfx(Sfx effect) async {
    if (!muted.value) effects.add(effect);
  }

  @override
  void dispose() {}
}
