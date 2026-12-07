import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Her kategorideki "Dinle ve Bul" en iyi yıldız sayısını tutar.
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._best, this._prefs);

  /// Kalıcı olmayan depo (testler ve önizleme için).
  ProgressStore.memory() : this._({}, null);

  static const _prefix = 'best_stars.';

  /// Cihazda kayıtlı skorları yükler.
  static Future<ProgressStore> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final best = {
        for (final key in prefs.getKeys().where((k) => k.startsWith(_prefix)))
          key.substring(_prefix.length): prefs.getInt(key) ?? 0,
      };
      return ProgressStore._(best, prefs);
    } catch (error) {
      debugPrint('Skorlar yüklenemedi: $error');
      return ProgressStore.memory();
    }
  }

  final Map<String, int> _best;
  final SharedPreferences? _prefs;

  int? bestFor(String categoryId) => _best[categoryId];

  /// Skoru kaydeder; yeni rekorsa `true` döner.
  bool record(String categoryId, int stars) {
    final previous = _best[categoryId];
    if (previous != null && stars <= previous) return false;
    _best[categoryId] = stars;
    _prefs?.setInt('$_prefix$categoryId', stars);
    notifyListeners();
    return previous != null || stars > 0;
  }
}

/// [ProgressStore]'u widget ağacına verir; değişince dinleyenler yenilenir.
class Progress extends InheritedNotifier<ProgressStore> {
  const Progress({
    super.key,
    required ProgressStore store,
    required super.child,
  }) : super(notifier: store);

  static ProgressStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<Progress>();
    assert(scope != null, 'Progress widget ağaçta bulunamadı.');
    return scope!.notifier!;
  }

  /// Değişiklikleri dinlemeden okur (dokunma olayları gibi build dışı yerler).
  static ProgressStore? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Progress>()?.notifier;
}
