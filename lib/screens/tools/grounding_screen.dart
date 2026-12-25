import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/calm_exercises.dart';

/// A gentle 5-4-3-2-1 senses grounding exercise with a timer.
class GroundingScreen extends StatefulWidget {
  const GroundingScreen({super.key, this.secondsPerStep = 30});

  /// Seconds allowed for each sense step. Tests may use a shorter value.
  final int secondsPerStep;

  @override
  State<GroundingScreen> createState() => _GroundingScreenState();
}

class _GroundingScreenState extends State<GroundingScreen> {
  Timer? _timer;
  bool _running = false;
  bool _finished = false;
  int _stepIndex = 0;
  int _remaining = 30;

  @override
  void initState() {
    super.initState();
    _remaining = widget.secondsPerStep;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  GroundingStep get _step => kGroundingSteps[_stepIndex];

  void _start() {
    if (_running || _finished) {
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
      _advance();
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _advance() {
    _timer?.cancel();
    setState(() {
      _running = false;
      if (_stepIndex + 1 >= kGroundingSteps.length) {
        _finished = true;
      } else {
        _stepIndex++;
        _remaining = widget.secondsPerStep;
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _finished = false;
      _stepIndex = 0;
      _remaining = widget.secondsPerStep;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Grounding')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: <Widget>[
          Text(
            'Notice your surroundings, one sense at a time.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (_finished)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.check_circle_outline,
                        size: 48, color: colours.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Well done. Take your time.',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Start again'),
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            Text(
              'Step ${_stepIndex + 1} of ${kGroundingSteps.length}',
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
                      _step.sense,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colours.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _step.prompt,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '$_remaining s',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: 1 - _remaining / widget.secondsPerStep,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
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
                    onPressed: _advance,
                    icon: const Icon(Icons.skip_next),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart'),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'May help you feel more settled, not a medical treatment. '
            'Move at your own pace.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colours.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
