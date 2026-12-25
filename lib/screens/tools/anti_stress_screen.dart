import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../data/external_app_links.dart';
import '../../services/external_links.dart';

/// Original, offline anti-stress toys plus an optional external Play Store
/// link. Nothing here collects data or makes medical claims.
class AntiStressScreen extends StatefulWidget {
  const AntiStressScreen({super.key, this.openExternally = launchExternally});

  /// How the Google Play link is opened. Tests pass a fake.
  final ExternalOpener openExternally;

  @override
  State<AntiStressScreen> createState() => _AntiStressScreenState();
}

class _AntiStressScreenState extends State<AntiStressScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final Widget toy = switch (_tab) {
      0 => const _BubblePop(),
      1 => const _FidgetSwitches(),
      2 => const _FidgetSpinner(),
      3 => const _DrawingPad(),
      _ => _ExternalAppCard(onOpen: _openPlayStore),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Anti-stress toys')),
      body: toy,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (int index) => setState(() => _tab = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(icon: Icon(Icons.bubble_chart_outlined), label: 'Bubbles'),
          NavigationDestination(icon: Icon(Icons.toggle_off_outlined), label: 'Switches'),
          NavigationDestination(icon: Icon(Icons.autorenew_outlined), label: 'Spinner'),
          NavigationDestination(icon: Icon(Icons.draw_outlined), label: 'Draw'),
          NavigationDestination(icon: Icon(Icons.open_in_new), label: 'More'),
        ],
      ),
    );
  }

  Future<void> _openPlayStore() async {
    bool opened = false;
    try {
      opened = await widget.openExternally(Uri.parse(antistressPlayStoreUrl));
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open Google Play. Search for Antistress by '
              'JindoBlu manually.',
            ),
          ),
        );
    }
  }
}

/// The optional outside app link, kept away from the offline toys.
class _ExternalAppCard extends StatelessWidget {
  const _ExternalAppCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          color: colours.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Antistress by JindoBlu',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Outside app on Google Play (search link). It has ads and '
                  'needs internet; the toys here are offline and ad-free.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colours.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open Google Play'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A simple 4 x 5 grid of bubbles to pop.
class _BubblePop extends StatefulWidget {
  const _BubblePop();

  @override
  State<_BubblePop> createState() => _BubblePopState();
}

class _BubblePopState extends State<_BubblePop> {
  static const int _count = 20;
  final Set<int> _popped = <int>{};

  @override
  Widget build(BuildContext context) {
    final ColorScheme colours = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Tap the bubbles. Popped: ${_popped.length} of $_count',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisExtent: 84,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: _count,
          itemBuilder: (BuildContext context, int index) {
            final bool isPopped = _popped.contains(index);
            return Semantics(
              button: true,
              selected: isPopped,
              label: isPopped ? 'Bubble ${index + 1} popped' : 'Bubble ${index + 1}',
              child: InkWell(
                key: Key('bubble_$index'),
                onTap: () => setState(() {
                  if (!_popped.add(index)) {
                    _popped.remove(index);
                  }
                }),
                child: Center(
                  child: AnimatedContainer(
                    width: 64,
                    height: 64,
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: isPopped
                          ? colours.surfaceContainerHighest
                          : colours.primaryContainer,
                      shape: BoxShape.circle,
                      border: Border.all(color: colours.outlineVariant),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isPopped ? '' : '${index + 1}',
                      style: isPopped
                          ? null
                          : Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: colours.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => setState(_popped.clear),
          icon: const Icon(Icons.restart_alt),
          label: const Text('Reset bubbles'),
        ),
      ],
    );
  }
}

/// Four tactile fidget switches, silent and offline.
class _FidgetSwitches extends StatefulWidget {
  const _FidgetSwitches();

  @override
  State<_FidgetSwitches> createState() => _FidgetSwitchesState();
}

class _FidgetSwitchesState extends State<_FidgetSwitches> {
  final List<bool> _on = <bool>[false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Flip the switches at your own pace.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _on.length; i++) ...<Widget>[
          Card(
            child: SwitchListTile(
              title: Text('Switch ${i + 1}'),
              subtitle: Text(_on[i] ? 'On' : 'Off'),
              value: _on[i],
              onChanged: (bool value) =>
                  setState(() => _on[i] = value),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// A slowly spinning fidget toy with a speed button.
class _FidgetSpinner extends StatefulWidget {
  const _FidgetSpinner();

  @override
  State<_FidgetSpinner> createState() => _FidgetSpinnerState();
}

class _FidgetSpinnerState extends State<_FidgetSpinner>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  bool _spinning = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleSpin() {
    setState(() {
      _spinning = !_spinning;
      if (_spinning) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  void _toggleSpeed() {
    setState(() {
      _controller.duration = _controller.duration ==
              const Duration(milliseconds: 1400)
          ? const Duration(milliseconds: 700)
          : const Duration(milliseconds: 1400);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colours = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Watch or stop the spinner.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        Center(
          child: RotationTransition(
            turns: _controller,
            child: SizedBox(
              width: 200,
              height: 200,
              child: CustomPaint(
                painter: _SpinnerPainter(colours.primary, colours.primaryContainer),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            FilledButton.icon(
              onPressed: _toggleSpin,
              icon: Icon(_spinning ? Icons.pause : Icons.play_arrow),
              label: Text(_spinning ? 'Stop' : 'Spin'),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: _toggleSpeed,
              child: const Text('Change speed'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.colour, this.fill);

  final Color colour;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centre = Offset(size.width / 2, size.height / 2);
    final double radius = min(size.width, size.height) / 2 - 12;
    final Paint arm = Paint()
      ..color = colour
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 3; i++) {
      final double angle = i * 2 * pi / 3;
      final Offset end = centre + Offset(cos(angle), sin(angle)) * radius;
      canvas.drawCircle(end, radius * 0.34, arm);
      canvas.drawLine(centre, end, Paint()
        ..color = colour
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round);
    }
    canvas.drawCircle(centre, radius * 0.32, Paint()..color = fill);
    canvas.drawCircle(centre, radius * 0.16, arm);
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) =>
      oldDelegate.colour != colour || oldDelegate.fill != fill;
}

/// A simple finger drawing pad kept in memory only.
class _DrawingPad extends StatefulWidget {
  const _DrawingPad();

  @override
  State<_DrawingPad> createState() => _DrawingPadState();
}

class _DrawingPadState extends State<_DrawingPad> {
  final List<List<Offset?>> _strokes = <List<Offset?>>[];
  Color _colour = const Color(0xFF2E7D6F);
  static const List<Color> _colours = <Color>[
    Color(0xFF2E7D6F),
    Color(0xFF1E4E8C),
    Color(0xFFA33E56),
    Color(0xFF424242),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colours = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Draw with your finger. Nothing is saved.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: <Widget>[
            for (final Color colour in _colours)
              InkWell(
                onTap: () => setState(() => _colour = colour),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colour,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _colour == colour
                          ? colours.onSurface
                          : colours.outlineVariant,
                      width: _colour == colour ? 3 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 300,
          decoration: BoxDecoration(
            color: colours.surface,
            border: Border.all(color: colours.outline),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: GestureDetector(
              onPanStart: (DragStartDetails details) => setState(() {
                _strokes.add(<Offset?>[details.localPosition]);
              }),
              onPanUpdate: (DragUpdateDetails details) => setState(() {
                _strokes.last.add(details.localPosition);
              }),
              onPanEnd: (_) => setState(() {
                _strokes.last.add(null);
              }),
              child: CustomPaint(
                painter: _DrawingPainter(_strokes, _colour),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(_strokes.clear),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Clear drawing'),
        ),
      ],
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.strokes, this.colour);

  final List<List<Offset?>> strokes;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = colour
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final List<Offset?> stroke in strokes) {
      for (int i = 1; i < stroke.length; i++) {
        final Offset? a = stroke[i - 1];
        final Offset? b = stroke[i];
        if (a != null && b != null) {
          canvas.drawLine(a, b, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
