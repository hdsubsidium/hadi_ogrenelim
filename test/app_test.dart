import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadi_ogrenelim/app.dart';
import 'package:hadi_ogrenelim/core/sound.dart';
import 'package:hadi_ogrenelim/data/catalog.dart';
import 'package:hadi_ogrenelim/features/quiz/quiz_engine.dart';
import 'package:hadi_ogrenelim/features/quiz/quiz_screen.dart';
import 'package:hadi_ogrenelim/features/splash/splash_screen.dart';
import 'package:hadi_ogrenelim/widgets/anim/motion.dart';
import 'package:hadi_ogrenelim/widgets/learning_card.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeSoundPlayer sound;

  setUp(() {
    sound = FakeSoundPlayer();
    // Bitmeyen süs animasyonları pumpAndSettle'ı kilitler.
    Motion.ambient = false;
  });

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(HadiOgrenelimApp(player: sound, showSplash: false));
    await tester.pumpAndSettle();
  }

  testWidgets('açılış ekranı ana sayfaya geçer', (tester) async {
    await tester.pumpWidget(HadiOgrenelimApp(player: sound));
    expect(find.text('Öğrenmeye hoş geldin'), findsOneWidget);

    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    expect(find.text('Bugün ne öğrenelim?'), findsOneWidget);
    expect(sound.effects, contains(Sfx.intro));
  });

  testWidgets('ana sayfada dört kategori var', (tester) async {
    await pumpHome(tester);
    for (final category in catalog) {
      expect(find.text(category.title), findsOneWidget);
    }
  });

  testWidgets('karta dokununca doğru ses çalar', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Hayvanlar'));
    await tester.pumpAndSettle();
    expect(sound.effects, contains(Sfx.open));

    await tester.tap(find.text('Lion'));
    await tester.pumpAndSettle();
    expect(sound.spoken, ['assets/audio/animals/Animal_S9.mp3']);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(sound.effects.last, Sfx.back);
    expect(find.text('Bugün ne öğrenelim?'), findsOneWidget);
  });

  testWidgets('sessiz modda ses çalmaz', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Sesi kapat'));
    await tester.pump();
    expect(find.byTooltip('Sesi aç'), findsOneWidget);

    await tester.ensureVisible(find.text('Alfabe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alfabe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(sound.spoken, isEmpty);
  });

  testWidgets('Dinle ve Bul: doğru cevap yıldız kazandırır', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final engine = QuizEngine(numbers.items, random: Random(5), totalRounds: 2);
    await tester.pumpWidget(
      Sound(
        player: sound,
        child: MaterialApp(
          home: QuizScreen(category: numbers, engine: engine),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Soru sesi çalındı; hangi sayı olduğunu sesten bul.
    String answerId() =>
        numbers.items.firstWhere((item) => item.audio == sound.spoken.last).id;

    final first = answerId();
    final wrong = numbers.items.firstWhere(
      (item) =>
          item.id != first &&
          find.byKey(ValueKey('1-${item.id}')).evaluate().isNotEmpty,
    );

    // Önce yanlış, sonra doğru: ilk denemede bilinmediği için yıldız yok.
    await tester.tap(find.byKey(ValueKey('1-${wrong.id}')));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byKey(ValueKey('1-$first')));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 400));

    // İkinci soru: ilk denemede doğru.
    await tester.tap(find.byKey(ValueKey('2-${answerId()}')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('2 sorudan 1 yıldız kazandın'), findsOneWidget);
  });

  testWidgets('Dinle ve Bul: erken yanlış dokunuş soru sesini iptal etmez', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final engine = QuizEngine(numbers.items, random: Random(5));
    final firstAnswer = QuizEngine(
      numbers.items,
      random: Random(5),
    ).nextRound();
    await tester.pumpWidget(
      Sound(
        player: sound,
        child: MaterialApp(
          home: QuizScreen(category: numbers, engine: engine),
        ),
      ),
    );

    // Soru sesi daha çalmadan (500 ms) iki farklı yanlış karta dokun.
    final wrongs = firstAnswer.options
        .where((item) => item != firstAnswer.answer)
        .take(2)
        .toList();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(ValueKey('1-${wrongs[0].id}')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(ValueKey('1-${wrongs[1].id}')));

    await tester.pump(const Duration(milliseconds: 400));
    expect(sound.spoken, [firstAnswer.answer.audio]);

    // İki kartın kırmızısı da kendiliğinden silinir.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byKey(ValueKey('1-${wrongs[0].id}')), findsOneWidget);
    final cards = tester.widgetList<LearningCard>(find.byType(LearningCard));
    expect(cards.every((card) => card.feedback == CardFeedback.none), isTrue);
  });
}
