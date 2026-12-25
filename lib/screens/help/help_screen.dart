import 'package:material_ui/material_ui.dart';

import '../../data/helplines.dart';
import '../../services/external_links.dart';
import '../../widgets/feature_preview.dart';

/// The Help tab.
///
/// Step 2: the offline Helplines list. Tap a number and the phone's dialer
/// opens with it filled in. Nothing is called until the user presses call.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key, this.openExternally = launchExternally});

  /// How links are opened. The app uses the real launcher; tests inject a
  /// fake so no real dialer or SMS app is touched.
  final ExternalOpener openExternally;

  Future<void> _openHelpline(BuildContext context, Helpline helpline) async {
    final String? number = helpline.dialNumber;
    if (number == null) {
      return;
    }

    bool opened = false;
    try {
      opened = await openExternally(dialerUri(number));
    } catch (_) {
      opened = false;
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open the dialer. Please dial ${helpline.number} '
              'manually.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            'Helplines',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap a number to open it in your phone\'s dialer. Nothing is '
            'called until you press call. Works without internet or login.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colours.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final Helpline helpline in kHelplines) ...<Widget>[
            _HelplineCard(
              helpline: helpline,
              onTap: helpline.isPlaceholder
                  ? null
                  : () => _openHelpline(context, helpline),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          Text(
            'More support',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const FeatureCard(
            item: FeatureItem(
              icon: Icons.favorite_outline,
              title: 'I need help now',
              note:
                  'A calm screen with call buttons and your trusted '
                  'contact. Coming soon.',
            ),
          ),
          const SizedBox(height: 12),
          const FeatureCard(
            item: FeatureItem(
              icon: Icons.shield_outlined,
              title: 'Safety plan',
              note:
                  'Your warning signs, coping steps, people to call and '
                  'safe places. Coming soon.',
            ),
          ),
          const SizedBox(height: 12),
          const FeatureCard(
            item: FeatureItem(
              icon: Icons.medical_services_outlined,
              title: 'Ambulance (108)',
              note: 'Opens your phone dialer with 108. Coming soon.',
            ),
          ),
        ],
      ),
    );
  }
}

/// One helpline row. Real numbers are tappable and show a call icon.
/// The placeholder row is muted, not tappable, and clearly labelled.
class _HelplineCard extends StatelessWidget {
  const _HelplineCard({required this.helpline, this.onTap});

  final Helpline helpline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;
    final bool isPlaceholder = helpline.isPlaceholder;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: isPlaceholder ? colours.surfaceContainerLow : colours.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isPlaceholder ? colours.outlineVariant : colours.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPlaceholder
                      ? colours.surfaceContainerHighest
                      : colours.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaceholder
                      ? Icons.person_outline
                      : Icons.phone_in_talk_outlined,
                  color: isPlaceholder
                      ? colours.onSurfaceVariant
                      : colours.onPrimaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      helpline.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isPlaceholder
                            ? colours.onSurfaceVariant
                            : colours.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (helpline.number != null)
                      Text(
                        helpline.number!,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colours.primary,
                          letterSpacing: 0.5,
                        ),
                      )
                    else
                      _PlaceholderTag(colours: colours),
                    const SizedBox(height: 6),
                    Text(
                      helpline.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colours.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (helpline.number != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(Icons.call, color: colours.primary, size: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The clearly marked "not confirmed yet" tag on placeholder helplines.
class _PlaceholderTag extends StatelessWidget {
  const _PlaceholderTag({required this.colours});

  final ColorScheme colours;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colours.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colours.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.info_outline, size: 16, color: colours.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Number to be confirmed',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colours.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
