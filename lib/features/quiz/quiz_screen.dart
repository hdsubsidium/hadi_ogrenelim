import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/progress.dart';
import '../../core/sound.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/anim/confetti.dart';
import '../../widgets/anim/entrance.dart';
import '../../widgets/anim/floating.dart';
import '../../widgets/anim/motion.dart';
import '../../widgets/learning_card.dart';
import '../../widgets/wave_header.dart';
import 'quiz_engine.dart';

/// "Dinle ve Bul": bir kelime çalınır, çocuk doğru kartı bulur.
/// İlk denemede bulunan her soru bir yıldız kazandırır.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.category, this.engine});

  final LearningCategory category;

  /// Testlerde sabit sıralı bir motor vermek için.
  final QuizEngine? engine;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizEngine _engine;
  late QuizRound _round;
  int _roundNumber = 1;
  int _stars = 0;
  bool _firstTry = true;
  bool _locked = false;
  bool _finished = false;
  bool _newRecord = false;
  int _streak = 0;
  String? _cheer;
  final Map<String, CardFeedback> _feedback = {};
  final _confetti = ConfettiController();
  final _random = math.Random();

  static const _cheers = [
    'Harika!',
    'Bravo!',
    'Süper!',
    'Aferin!',
    'Çok güzel!',
    'Yaşasın!',
  ];

  /// Soru sesini çalan ya da sonraki soruya geçen zamanlayıcı.
  Timer? _flowTimer;

  /// Yanlış kartların kırmızısını silen zamanlayıcılar; her kartın kendi
  /// zamanlayıcısı var, böylece birbirlerini ve soru sesini iptal etmezler.
  final Map<String, Timer> _resetTimers = {};

  SoundPlayer get _sound => Sound.of(context);

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _engine = widget.engine ?? QuizEngine(widget.category.items);
    _round = _engine.nextRound();
    _roundNumber = 1;
    _stars = 0;
    _firstTry = true;
    _locked = false;
    _finished = false;
    _newRecord = false;
    _streak = 0;
    _cheer = null;
    _clearFeedback();
    _flow(const Duration(milliseconds: 500), _playQuestion);
  }

  @override
  void dispose() {
    _flowTimer?.cancel();
    _clearFeedback();
    _confetti.dispose();
    super.dispose();
  }

  void _flow(Duration delay, VoidCallback action) {
    _flowTimer?.cancel();
    _flowTimer = Timer(delay, () {
      if (mounted) action();
    });
  }

  void _clearFeedback() {
    for (final timer in _resetTimers.values) {
      timer.cancel();
    }
    _resetTimers.clear();
    _feedback.clear();
  }

  void _playQuestion() => _sound.speak(_round.answer.audio);

  void _choose(LearningItem item) {
    if (_locked) return;
    if (item == _round.answer) {
      HapticFeedback.mediumImpact();
      _sound.speak(item.audio);
      setState(() {
        _locked = true;
        if (_firstTry) {
          _stars++;
          _streak++;
        }
        _cheer = _streak >= 3
            ? '$_streak tane üst üste!'
            : _cheers[_random.nextInt(_cheers.length)];
        _feedback[item.id] = CardFeedback.correct;
      });
      _confetti.burst(
        origin: const Offset(0.5, 0.55),
        count: _streak >= 3 ? 60 : 30,
        power: 0.7,
      );
      _flow(const Duration(milliseconds: 1300), _nextRound);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _firstTry = false;
        _streak = 0;
        _feedback[item.id] = CardFeedback.wrong;
      });
      _resetTimers[item.id]?.cancel();
      _resetTimers[item.id] = Timer(const Duration(milliseconds: 700), () {
        _resetTimers.remove(item.id);
        if (mounted) setState(() => _feedback.remove(item.id));
      });
    }
  }

  void _nextRound() {
    if (_roundNumber >= _engine.totalRounds) {
      final record =
          Progress.read(context)?.record(widget.category.id, _stars) ?? false;
      setState(() {
        _finished = true;
        _newRecord = record;
        _cheer = null;
      });
      if (record || _stars >= _engine.totalRounds * 0.6) {
        _confetti
          ..burst(origin: const Offset(0.2, 0.5), count: 60)
          ..burst(origin: const Offset(0.8, 0.5), count: 60);
      }
      return;
    }
    setState(() {
      _cheer = null;
      _roundNumber++;
      _round = _engine.nextRound();
      _firstTry = true;
      _locked = false;
      _clearFeedback();
    });
    _flow(const Duration(milliseconds: 350), _playQuestion);
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _sound.sfx(Sfx.back);
      },
      child: Scaffold(
        body: ConfettiLayer(
          controller: _confetti,
          child: Column(
            children: [
              WaveHeader(
                title: 'Dinle ve Bul',
                subtitle: _finished
                    ? category.title
                    : '${category.title} · $_roundNumber / ${_engine.totalRounds}',
                gradient: category.gradient,
                height: 230,
                trailing: _StarCounter(stars: _stars),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _finished ? _results() : _question(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _question() {
    final category = widget.category;
    return LayoutBuilder(
      key: const ValueKey('question'),
      builder: (context, constraints) {
        final gridSize = math.min(constraints.maxWidth - 32, 520.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Column(
            children: [
              _Pulse(
                active: !_locked,
                child: FilledButton.icon(
                  onPressed: _playQuestion,
                  style: FilledButton.styleFrom(
                    backgroundColor: category.gradient.last,
                    minimumSize: const Size(220, 64),
                  ),
                  icon: const Icon(Icons.volume_up_rounded, size: 32),
                  label: const Text('Tekrar dinle'),
                ),
              ),
              SizedBox(
                height: 56,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    switchInCurve: Curves.elasticOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: _cheer == null
                        ? const SizedBox.shrink()
                        : _CheerBubble(
                            key: ValueKey('$_roundNumber-$_cheer'),
                            text: _cheer!,
                            color: category.gradient.last,
                          ),
                  ),
                ),
              ),
              SizedBox(
                width: gridSize,
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    for (final (i, item) in _round.options.indexed)
                      Entrance(
                        key: ValueKey('$_roundNumber-${item.id}'),
                        delay: Duration(milliseconds: i * 70),
                        child: LearningCard(
                          item: item,
                          style: category.style,
                          index: category.items.indexOf(item),
                          showLabel: category.style == CardStyle.glyph
                              ? false
                              : _feedback[item.id] == CardFeedback.correct,
                          feedback: _feedback[item.id] ?? CardFeedback.none,
                          onTap: () => _choose(item),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _results() {
    final total = _engine.totalRounds;
    final message = switch (_stars / total) {
      >= 0.9 => 'Harikasın!',
      >= 0.6 => 'Çok iyi!',
      _ => 'Güzel deneme!',
    };
    return Center(
      key: const ValueKey('results'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Entrance(
              scale: 0,
              offset: Offset(0, -0.5),
              duration: Duration(milliseconds: 900),
              child: Floating(
                amplitude: 6,
                tilt: 0.12,
                period: Duration(milliseconds: 1600),
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: 110,
                  color: AppColors.star,
                  shadows: [
                    Shadow(
                      color: Color(0x55FFA000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
            if (_newRecord)
              const Entrance(
                delay: Duration(milliseconds: 600),
                scale: 0.2,
                child: _RecordBadge(),
              ),
            const SizedBox(height: 8),
            _StarRow(earned: _stars, total: total),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontFamily: kUiFont,
                fontWeight: FontWeight.w800,
                fontSize: 44,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$total sorudan $_stars yıldız kazandın',
              style: const TextStyle(fontSize: 20, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => setState(_start),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Tekrar oyna'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.grid_view_rounded),
                  label: const Text('Kartlara dön'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StarCounter extends StatelessWidget {
  const _StarCounter({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars yıldız',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.star, size: 30),
            const SizedBox(width: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$stars',
                key: ValueKey(stars),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Doğru cevaptan sonra beliren tezahürat balonu.
class _CheerBubble extends StatelessWidget {
  const _CheerBubble({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: kUiFont,
          fontWeight: FontWeight.w800,
          fontSize: 24,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Soru beklerken "Tekrar dinle" düğmesini nefes alır gibi büyütüp küçültür.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child, required this.active});

  final Widget child;
  final bool active;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  void _sync() {
    if (widget.active && Motion.ambientOf(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(
        begin: 1.0,
        end: 1.07,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// Sonuç ekranında tek tek dolan yıldızlar.
class _StarRow extends StatelessWidget {
  const _StarRow({required this.earned, required this.total});

  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 2,
      children: [
        for (var i = 0; i < total; i++)
          Entrance(
            delay: Duration(milliseconds: 500 + i * 110),
            scale: 0,
            offset: const Offset(0, -0.8),
            child: Icon(
              i < earned ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 32,
              color: i < earned ? AppColors.star : const Color(0xFFD9D5E8),
            ),
          ),
      ],
    );
  }
}

class _RecordBadge extends StatelessWidget {
  const _RecordBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD43B), Color(0xFFFF922B)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Text(
        'Yeni rekor!',
        style: TextStyle(
          fontFamily: kUiFont,
          fontWeight: FontWeight.w800,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
    );
  }
}
