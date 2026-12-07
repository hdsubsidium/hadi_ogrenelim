import 'package:material_ui/material_ui.dart';

/// Uygulamanın renk paleti.
abstract final class AppColors {
  static const background = Color(0xFFFFF8EE);
  static const ink = Color(0xFF2D2A4A);
  static const inkSoft = Color(0xFF6B6888);
  static const surface = Colors.white;
  static const primary = Color(0xFF7048E8);
  static const success = Color(0xFF2FB344);
  static const star = Color(0xFFFFC107);

  /// Harf ve rakam kartlarında sırayla kullanılan neşeli renkler.
  static const playful = <Color>[
    Color(0xFFE8590C),
    Color(0xFF1C7ED6),
    Color(0xFF2F9E44),
    Color(0xFFD6336C),
    Color(0xFF7048E8),
    Color(0xFF0C8599),
    Color(0xFFF08C00),
    Color(0xFFAE3EC9),
  ];

  static Color playfulAt(int index) => playful[index % playful.length];
}

/// Türkçe arayüz yazı tipi (Baloo 2). Bütün Türkçe harfleri içerir.
const kUiFont = 'Baloo2';

/// İngilizce öğrenme içeriği (harfler, rakamlar, İngilizce kelimeler) için
/// el çizimi görünümlü yazı tipi. ğ, ş, İ harflerini içermediği için Türkçe
/// metinlerde kullanılmamalı.
const kDisplayFont = 'CabinSketch';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    surface: AppColors.background,
  );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kUiFont,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: const TextStyle(
          fontFamily: kUiFont,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
  );
}
