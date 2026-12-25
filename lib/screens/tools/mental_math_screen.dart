import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../services/math_stats_store.dart';
import '../../services/mental_math.dart';

/// A short, private mental-math round: three levels, timed or untimed.
class MentalMathScreen extends StatefulWidget {
  const MentalMathScreen({
    super.key,
    required this.statsStore,
    this.random,
    this.secondsPerQuestion = 20,
  });

  /// Private best score and streak, saved only on this phone.
  final MathStatsStore statsStore;

  /// Injectable random source so tests can use a fixed seed.
  final Random? random;

  /// Seconds allowed per question in timed mode. Tests may shorten this.
  final int secondsPerQuestion;

  @override
  State<MentalMathScreen> createState() => _MentalMathScreenState();
}

class _MentalMathScreenState extends State<MentalMathScreen> {
  final TextEditingController _answerController = TextEditingController();
  Timer? _timer;

  MathLevel _level = MathLevel.easy;
  bool _timed = false;
  bool _playing = false;
  bool _finished = false;
  bool _answerChecked = false;
  int _remaining = 20;
  int _index = 0;
  int _score = 0;
  String? _feedback;
  List<MathQuestion> _questions = <MathQuestion>[];

  @override
  void initState() {
    super.initState();
    _remaining = widget.secondsPerQuestion;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _answerController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!_timed) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      if (_remaining > 1) {
        setState(() => _remaining--);
      } else {
        _checkAnswer();
      }
    });
  }

  void _startRound() {
    _timer?.cancel();
    setState(() {
      _questions = makeRound(_level, random: widget.random);
      _index = 0;
      _score = 0;
      _playing = true;
      _finished = false;
      _answerChecked = false;
      _feedback = null;
      _answerController.clear();
      _remaining = widget.secondsPerQuestion;
    });
    _startTimer();
  }

  void _checkAnswer() {
    if (_answerChecked || !_playing) {
      return;
    }
    _timer?.cancel();
    final MathQuestion question = _questions[_index];
    final bool correct = isCorrectAnswer(question, _answerController.text);
    setState(() {
      if (correct) {
        _score++;
      }
      _answerChecked = true;
      _feedback = correct ? 'Correct.' : 'The answer was ${question.answer}.';
    });
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      _timer?.cancel();
      setState(() {
        _playing = false;
        _finished = true;
      });
      await widget.statsStore.recordRound(_score);
      return;
    }
    setState(() {
      _index++;
      _answerChecked = false;
      _feedback = null;
      _answerController.clear();
      _remaining = widget.secondsPerQuestion;
    });
    _startTimer();
  }

  void _stopRound() {
    _timer?.cancel();
    setState(() {
      _playing = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mental math')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: <Widget>[
          Text(
            'A quiet little challenge for your mind.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (_playing) ...<Widget>[
            Text(
              'Question ${_index + 1} of ${_questions.length} - '
              '${_level.label}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colours.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    Text(
                      _questions[_index].prompt,
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colours.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _answerController,
                      keyboardType: TextInputType.number,
                      enabled: !_answerChecked,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        labelText: 'Your answer',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) =>
                          _answerChecked ? _next() : _checkAnswer(),
                    ),
                    if (_timed) ...<Widget>[
                      const SizedBox(height: 16),
                      Text('$_remaining s'),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: 1 - _remaining / widget.secondsPerQuestion,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                    if (_feedback != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        _feedback!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _answerChecked ? _next : _checkAnswer,
              icon: Icon(_answerChecked ? Icons.arrow_forward : Icons.check),
              label: Text(
                _answerChecked
                    ? (_index + 1 >= _questions.length
                        ? 'See result'
                        : 'Next question')
                    : 'Check answer',
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _stopRound,
              child: const Text('Stop round'),
            ),
          ] else if (_finished) ...<Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.emoji_events_outlined,
                        size: 48, color: colours.primary),
                    const SizedBox(height: 12),
                    Text(
                      'You got $_score out of ${_questions.length}.',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text('Best score: ${widget.statsStore.bestScore}'),
                    Text('Current streak: ${widget.statsStore.streak}'),
                    Text('Best streak: ${widget.statsStore.bestStreak}'),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _startRound,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Play again'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _stopRound,
                      child: const Text('Change level'),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...<Widget>[
            Text('Choose a level',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final MathLevel level in MathLevel.values)
                  ChoiceChip(
                    label: Text(level.label),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _level.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colours.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Timed round'),
              subtitle: const Text('20 seconds per question'),
              value: _timed,
              onChanged: (bool value) => setState(() => _timed = value),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _startRound,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start round'),
            ),
            const SizedBox(height: 24),
            Text(
              'Scores and streaks stay on this phone. No account and no '
              'public leaderboard.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colours.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
