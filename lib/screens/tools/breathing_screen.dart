import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/calm_exercises.dart';

/// A guided breathing timer with a calm rhythm and no internet needed.
class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  BreathingExercise _exercise = kBreathingExercises.first;
  Timer? _timer;
  bool _running = false;
  int _phaseIndex = 0;
  int _remaining = kBreathingExercises.first.phases.first.seconds;
  int _cycles = 0;

  BreathingPhase get _phase => _exercise.phases[_phaseIndex];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectExercise(BreathingExercise exercise) {
    _timer?.cancel();
    setState(() {
      _exercise = exercise;
      _running = false;
      _phaseIndex = 0;
      _remaining = exercise.phases.first.seconds;
      _cycles = 0;
    });
  }

  void _start() {
    if (_running) {
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      if (_remaining > 1) {
        setState(() => _remaining--);
        return;
      }
      final int next = _phaseIndex + 1;
      if (next >= _exercise.phases.length) {
        setState(() {
          _cycles++;
          _phaseIndex = 0;
          _remaining = _exercise.phases.first.seconds;
        });
      } else {
        setState(() {
          _phaseIndex = next;
          _remaining = _exercise.phases[next].seconds;
        });
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _phaseIndex = 0;
      _remaining = _exercise.phases.first.seconds;
      _cycles = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Breathing')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: <Widget>[
          Text(
            'A slow rhythm may help you feel steadier.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final BreathingExercise exercise in kBreathingExercises)
                ChoiceChip(
                  label: Text(exercise.name),
                  selected: _exercise.id == exercise.id,
                  onSelected: (_) => _selectExercise(exercise),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _exercise.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colours.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: Center(
                      child: Text(
                        '$_remaining',
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colours.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _running ? _phase.label : 'Ready when you are',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: 1 - _remaining / _phase.seconds,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rounds finished: $_cycles',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colours.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? _pause : _start,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? 'Pause' : 'Start'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'This is a simple breathing timer, not a medical treatment. '
            'Stop if you feel uncomfortable.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colours.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
