import 'dart:math';

import '../../data/models.dart';

/// Tek bir soru: çalınan ses ve seçenekler.
class QuizRound {
  const QuizRound({required this.answer, required this.options});

  final LearningItem answer;
  final List<LearningItem> options;
}

/// "Dinle ve Bul" oyununun kuralları. Arayüzden bağımsızdır, test edilebilir.
class QuizEngine {
  QuizEngine(
    this.items, {
    Random? random,
    this.optionCount = 4,
    this.totalRounds = 10,
  }) : assert(items.length >= 2, 'Oyun için en az iki öğe gerekir.'),
       _random = random ?? Random();

  final List<LearningItem> items;
  final int optionCount;
  final int totalRounds;
  final Random _random;

  final List<LearningItem> _recent = [];

  /// Yeni bir soru üretir. Son birkaç cevap hemen tekrar sorulmaz.
  QuizRound nextRound() {
    final memory = min(3, items.length - 1);
    final candidates = items.where((item) => !_recent.contains(item)).toList();
    final answer = candidates[_random.nextInt(candidates.length)];

    _recent.add(answer);
    while (_recent.length > memory) {
      _recent.removeAt(0);
    }

    final distractors = items.where((item) => item != answer).toList()
      ..shuffle(_random);
    final options = [
      answer,
      ...distractors.take(min(optionCount, items.length) - 1),
    ]..shuffle(_random);

    return QuizRound(answer: answer, options: options);
  }
}
