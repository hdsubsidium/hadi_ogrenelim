import 'package:flutter/painting.dart';

/// Kartların nasıl görüneceği.
enum CardStyle {
  /// Büyük harf ya da rakam.
  glyph,

  /// Renk örneği.
  swatch,

  /// Resim.
  picture,
}

/// Öğrenilecek tek bir şey: bir harf, bir sayı, bir renk ya da bir hayvan.
class LearningItem {
  const LearningItem({
    required this.id,
    required this.label,
    required this.audio,
    this.translation,
    this.english,
    this.image,
    this.color,
  });

  /// Kategori içinde benzersiz kimlik.
  final String id;

  /// Kartta görünen ana metin ("A", "3", "Lion").
  final String label;

  /// Türkçe karşılığı ("Aslan", "Üç").
  final String? translation;

  /// İngilizce yazılışı, etiket bir sembolse ("Three").
  final String? english;

  final String audio;
  final String? image;
  final Color? color;

  /// Ekran okuyucular için açıklama.
  String get semanticLabel =>
      [label, english, translation].whereType<String>().join(', ');
}

class LearningCategory {
  const LearningCategory({
    required this.id,
    required this.title,
    required this.englishTitle,
    required this.gradient,
    required this.style,
    required this.items,
    this.coverText,
    this.coverImage,
  });

  final String id;

  /// Türkçe başlık ("Hayvanlar").
  final String title;

  /// İngilizce başlık ("Animals").
  final String englishTitle;

  final List<Color> gradient;
  final CardStyle style;
  final List<LearningItem> items;

  /// Ana sayfa kartındaki küçük önizleme ("ABC", "123").
  final String? coverText;
  final String? coverImage;

  /// Bütün ses ve resim dosyalarının yolları.
  Iterable<String> get assetPaths sync* {
    for (final item in items) {
      yield item.audio;
      if (item.image != null) yield item.image!;
    }
  }
}
