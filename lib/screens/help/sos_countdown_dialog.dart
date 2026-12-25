import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A short, cancellable countdown shown before SOS continues.
///
/// Pops with `true` when the countdown finishes, or `false` when the user
/// cancels (or presses the back button).
class SosCountdownDialog extends StatefulWidget {
  const SosCountdownDialog({super.key, this.seconds = 5});

  /// Number of seconds to count down from. Tests may use a shorter value.
  final int seconds;

  @override
  State<SosCountdownDialog> createState() => _SosCountdownDialogState();
}

class _SosCountdownDialogState extends State<SosCountdownDialog> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      if (_remaining <= 1) {
        timer.cancel();
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _remaining--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _cancel() {
    _timer?.cancel();
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _cancel();
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.sos, color: colours.error, size: 48),
              const SizedBox(height: 12),
              Text(
                'Sending SOS in',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_remaining',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colours.error,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: _remaining / widget.seconds,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 16),
              Text(
                'We will get your location and open an SMS to your trusted '
                'contacts. You press send. Tap Cancel if this was a mistake.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _cancel,
                  style: FilledButton.styleFrom(
                    backgroundColor: colours.secondaryContainer,
                    foregroundColor: colours.onSecondaryContainer,
                    minimumSize: const Size(64, 60),
                  ),
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel SOS'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
