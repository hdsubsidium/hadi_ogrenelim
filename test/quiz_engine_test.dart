import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadi_ogrenelim/data/catalog.dart';
import 'package:hadi_ogrenelim/data/models.dart';
import 'package:hadi_ogrenelim/features/quiz/quiz_engine.dart';

void main() {
  group('QuizEngine', () {
    test('her soruda cevap seçeneklerin içinde ve seçenekler benzersiz', () {
      final engine = QuizEngine(animals.items, random: Random(1));
      for (var i = 0; i < 200; i++) {
        final round = engine.nextRound();
        expect(round.options, hasLength(4));
        expect(round.options, contains(round.answer));
        expect(round.options.toSet(), hasLength(4));
      }
    });

    test('aynı cevap art arda sorulmaz', () {
      final engine = QuizEngine(alphabet.items, random: Random(7));
      final answers = [for (var i = 0; i < 300; i++) engine.nextRound().answer];
      for (var i = 3; i < answers.length; i++) {
        final window = answers.sublist(i - 3, i + 1);
        expect(window.toSet(), hasLength(4), reason: 'tur $i');
      }
    });

    test('bütün öğeler zamanla sorulur', () {
      final engine = QuizEngine(numbers.items, random: Random(3));
      final asked = {for (var i = 0; i < 200; i++) engine.nextRound().answer};
      expect(asked, hasLength(numbers.items.length));
    });

    test('seçenek sayısından az öğe varsa hepsini gösterir', () {
      const items = [
        LearningItem(id: 'a', label: 'A', audio: 'a.mp3'),
        LearningItem(id: 'b', label: 'B', audio: 'b.mp3'),
      ];
      final engine = QuizEngine(items, random: Random(2));
      for (var i = 0; i < 20; i++) {
        final round = engine.nextRound();
        expect(round.options.toSet(), items.toSet());
      }
    });
  });
}
