import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadi_ogrenelim/core/sound.dart';
import 'package:hadi_ogrenelim/data/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Eski sürümde kod, diskte olmayan klasörlere işaret ediyordu ve hiçbir
  // hayvan resmi ya da sesi yüklenmiyordu. Bu test aynı hatayı yakalar:
  // rootBundle yalnızca hem diskte olan hem de pubspec'te tanımlı dosyaları
  // yükleyebilir.
  for (final category in catalog) {
    test('${category.id}: bütün dosyalar uygulamaya paketlenmiş', () async {
      for (final path in category.assetPaths) {
        await expectLater(
          rootBundle.load(path),
          completes,
          reason: '$path bulunamadı',
        );
      }
    });

    // Cabin Sketch yazı tipinde ğ, ş, İ gibi harfler yok; bu yazı tipiyle
    // çizilen metinler (kart etiketi, İngilizce kelime, kapak) ASCII olmalı.
    test('${category.id}: el yazısı fontuyla çizilen metinler ASCII', () {
      final ascii = RegExp(r'^[\x20-\x7E]*$');
      final texts = [
        ?category.coverText,
        for (final item in category.items) ...[item.label, ?item.english],
      ];
      for (final text in texts) {
        expect(text, matches(ascii));
      }
    });

    test('${category.id}: kimlikler benzersiz', () {
      final ids = category.items.map((item) => item.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });
  }

  test('arayüz sesleri paketlenmiş', () async {
    for (final effect in Sfx.values) {
      await expectLater(rootBundle.load(effect.asset), completes);
    }
  });

  test('kapak resimleri ve arka planlar paketlenmiş', () async {
    final images = [
      for (final category in catalog) ?category.coverImage,
      'assets/images/logo.png',
      'assets/images/bg-top.png',
      'assets/images/bg-bottom.png',
      'assets/images/bg-stars.png',
    ];
    for (final path in images) {
      await expectLater(rootBundle.load(path), completes, reason: path);
    }
  });
}
