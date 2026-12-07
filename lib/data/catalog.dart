import 'package:flutter/painting.dart';

import 'models.dart';

/// Uygulamadaki bütün içerik. Yeni bir kelime eklemek için listeye bir satır
/// eklemek yeterli; `test/catalog_test.dart` dosya yollarını kontrol eder.
final catalog = <LearningCategory>[animals, colors, numbers, alphabet];

const animals = LearningCategory(
  id: 'animals',
  title: 'Hayvanlar',
  englishTitle: 'Animals',
  gradient: [Color(0xFF51CF66), Color(0xFF0CA678)],
  style: CardStyle.picture,
  coverImage: 'assets/images/animals/Animal_9.png',
  items: [
    _Animal('lion', 'Lion', 'Aslan', 9),
    _Animal('tiger', 'Tiger', 'Kaplan', 10),
    _Animal('crocodile', 'Crocodile', 'Timsah', 1),
    _Animal('ox', 'Ox', 'Öküz', 2),
    _Animal('deer', 'Deer', 'Geyik', 3),
    _Animal('pig', 'Pig', 'Domuz', 4),
    _Animal('elephant', 'Elephant', 'Fil', 5),
    _Animal('dog', 'Dog', 'Köpek', 6),
    _Animal('zebra', 'Zebra', 'Zebra', 7),
    _Animal('goat', 'Goat', 'Keçi', 8),
  ],
);

const colors = LearningCategory(
  id: 'colors',
  title: 'Renkler',
  englishTitle: 'Colors',
  gradient: [Color(0xFFFFA94D), Color(0xFFFF6B6B)],
  style: CardStyle.swatch,
  items: [
    _Colour('red', 'Red', 'Kırmızı', Color(0xFFF44336)),
    _Colour('green', 'Green', 'Yeşil', Color(0xFF4CAF50)),
    _Colour('purple', 'Purple', 'Mor', Color(0xFF9C27B0)),
    _Colour('blue', 'Blue', 'Mavi', Color(0xFF2196F3)),
    _Colour('pink', 'Pink', 'Pembe', Color(0xFFEC407A)),
    _Colour('yellow', 'Yellow', 'Sarı', Color(0xFFFFEB3B)),
    _Colour('orange', 'Orange', 'Turuncu', Color(0xFFFF9800)),
    _Colour('brown', 'Brown', 'Kahverengi', Color(0xFF795548)),
    _Colour('black', 'Black', 'Siyah', Color(0xFF212121)),
    _Colour('white', 'White', 'Beyaz', Color(0xFFFFFFFF)),
  ],
);

const numbers = LearningCategory(
  id: 'numbers',
  title: 'Sayılar',
  englishTitle: 'Numbers',
  gradient: [Color(0xFF4DABF7), Color(0xFF4263EB)],
  style: CardStyle.glyph,
  coverText: '123',
  items: [
    _Number(1, 'One', 'Bir'),
    _Number(2, 'Two', 'İki'),
    _Number(3, 'Three', 'Üç'),
    _Number(4, 'Four', 'Dört'),
    _Number(5, 'Five', 'Beş'),
    _Number(6, 'Six', 'Altı'),
    _Number(7, 'Seven', 'Yedi'),
    _Number(8, 'Eight', 'Sekiz'),
    _Number(9, 'Nine', 'Dokuz'),
    _Number(10, 'Ten', 'On'),
  ],
);

final alphabet = LearningCategory(
  id: 'alphabet',
  title: 'Alfabe',
  englishTitle: 'Alphabet',
  gradient: const [Color(0xFFB197FC), Color(0xFF7048E8)],
  style: CardStyle.glyph,
  coverText: 'ABC',
  items: [
    for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''))
      LearningItem(
        id: letter,
        label: letter,
        audio: 'assets/audio/alphabet/kid-${letter.toLowerCase()}.mp3',
      ),
  ],
);

// Aşağıdaki yardımcılar, dosya yollarının tek bir yerde üretilmesini sağlar.

class _Animal extends LearningItem {
  const _Animal(String id, String name, String turkish, int file)
    : super(
        id: id,
        label: name,
        translation: turkish,
        image: 'assets/images/animals/Animal_$file.png',
        audio: 'assets/audio/animals/Animal_S$file.mp3',
      );
}

class _Colour extends LearningItem {
  const _Colour(String id, String name, String turkish, Color color)
    : super(
        id: id,
        label: name,
        translation: turkish,
        color: color,
        audio: 'assets/audio/colors/$id.mp3',
      );
}

class _Number extends LearningItem {
  const _Number(int n, String word, String turkish)
    : super(
        id: '$n',
        label: '$n',
        english: word,
        translation: turkish,
        audio: 'assets/audio/numbers/kid-$n.mp3',
      );
}
