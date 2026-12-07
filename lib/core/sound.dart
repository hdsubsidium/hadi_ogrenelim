import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

/// Kısa arayüz sesleri.
enum Sfx {
  intro('assets/audio/intro/intro1.mp3'),
  open('assets/audio/sfx/push.wav'),
  back('assets/audio/sfx/back.wav');

  const Sfx(this.asset);
  final String asset;
}

/// Uygulamanın ses çalma arayüzü. Testlerde sahte bir sürümle değiştirilir.
abstract class SoundPlayer {
  /// Sessiz modda hiçbir ses çalınmaz.
  ValueNotifier<bool> get muted;

  /// Bir kelimenin/harfin sesini çalar; önceki kelime sesi varsa keser.
  Future<void> speak(String asset);

  /// Bir arayüz sesi çalar; kelime sesiyle çakışmaz.
  Future<void> sfx(Sfx effect);

  void dispose();
}

/// `just_audio` tabanlı gerçek ses çalar.
///
/// Uygulama boyunca yalnızca iki oynatıcı kullanılır (kelime + efekt).
/// Eski sürümde her ekran ve her kart kendi oynatıcısını açıyordu.
class JustAudioSoundPlayer implements SoundPlayer {
  AudioPlayer? _voice;
  AudioPlayer? _effects;
  int _voiceRequest = 0;

  @override
  final ValueNotifier<bool> muted = ValueNotifier(false);

  @override
  Future<void> speak(String asset) async {
    if (muted.value) return;
    final request = ++_voiceRequest;
    final player = _voice ??= AudioPlayer();
    try {
      await player.stop();
      await player.setAsset(asset);
      // Arka arkaya hızlı dokunuşlarda yalnızca son istenen ses çalsın.
      if (request != _voiceRequest) return;
      unawaited(player.play());
    } catch (error) {
      debugPrint('Ses çalınamadı ($asset): $error');
    }
  }

  @override
  Future<void> sfx(Sfx effect) async {
    if (muted.value) return;
    final player = _effects ??= AudioPlayer();
    try {
      await player.setAsset(effect.asset);
      unawaited(player.play());
    } catch (error) {
      // Örneğin web'de, kullanıcı dokunmadan çalınan sesler tarayıcı
      // tarafından engellenir; bu beklenen bir durumdur.
      debugPrint('Efekt çalınamadı (${effect.name}): $error');
    }
  }

  @override
  void dispose() {
    _voice?.dispose();
    _effects?.dispose();
    muted.dispose();
  }
}

/// [SoundPlayer]'ı widget ağacına verir.
class Sound extends InheritedWidget {
  const Sound({super.key, required this.player, required super.child});

  final SoundPlayer player;

  static SoundPlayer of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<Sound>();
    assert(scope != null, 'Sound widget ağaçta bulunamadı.');
    return scope!.player;
  }

  @override
  bool updateShouldNotify(Sound oldWidget) => player != oldWidget.player;
}
