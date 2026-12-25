import 'package:material_ui/material_ui.dart';

import '../../data/helplines.dart';
import '../../services/external_links.dart';
import '../../services/location_service.dart';
import '../../services/sos_flow.dart';
import '../../services/trusted_contacts_store.dart';
import '../../widgets/feature_preview.dart';

void _doNothing() {}

/// The Help tab: SOS with location, the offline Helplines list, and
/// previews of features still to come.
class HelpScreen extends StatelessWidget {
  const HelpScreen({
    super.key,
    required this.contactsStore,
    this.locationService = const GeolocatorLocationService(),
    this.openExternally = launchExternally,
    this.onOpenSettings = _doNothing,
    this.onOpenHelpNow = _doNothing,
  });

  /// Trusted contacts saved on this phone, used for SOS.
  final TrustedContactsStore contactsStore;

  /// How the current location is found. Tests pass a fake.
  final LocationService locationService;

  /// How links (dialer, SMS app) are opened. Tests pass a fake.
  final ExternalOpener openExternally;

  /// Switches to the Settings tab so the user can add a trusted contact.
  final VoidCallback onOpenSettings;

  /// Opens the "I need help now" calm screen.
  final VoidCallback onOpenHelpNow;

  Future<void> _callNumber(BuildContext context, String number) => openDialer(
        context: context,
        openExternally: openExternally,
        number: number,
      );

  Future<void> _openHelpline(BuildContext context, Helpline helpline) async {
    final String? number = helpline.dialNumber;
    if (number == null) {
      return;
    }
    await _callNumber(context, number);
  }

  Future<void> _startSos(BuildContext context) => startSosFlow(
        context: context,
        contactsStore: contactsStore,
        locationService: locationService,
        openExternally: openExternally,
        onOpenSettings: onOpenSettings,
      );

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListenableBuilder(
        listenable: contactsStore,
        builder: (BuildContext context, Widget? child) {
          final int contactCount = contactsStore.contacts.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              _SosCard(
                contactCount: contactCount,
                onStartSos: () => _startSos(context),
              ),
              const SizedBox(height: 24),
              Text(
                'Helplines',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap a number to open it in your phone\'s dialer. Nothing is '
                'called until you press call. Works without internet or '
                'login.',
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
              FeatureCard(
                item: const FeatureItem(
                  icon: Icons.favorite_outline,
                  title: 'I need help now',
                  note:
                      'A calm screen with call buttons and your trusted '
                      'contact.',
                ),
                onTap: onOpenHelpNow,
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
          );
        },
      ),
    );
  }
}

/// The SOS button and a short, honest explanation of what it does.
class _SosCard extends StatelessWidget {
  const _SosCard({required this.contactCount, required this.onStartSos});

  final int contactCount;
  final VoidCallback onStartSos;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;
    final Color onCard = colours.onErrorContainer;
    final String contactSummary = switch (contactCount) {
      0 => 'No trusted contacts saved yet. You will be asked to add one.',
      1 => 'Will open an SMS to 1 trusted contact.',
      _ => 'Will open an SMS to $contactCount trusted contacts.',
    };

    return Card(
      color: colours.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.sos, color: onCard, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'SOS with location',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: onCard,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Opens your SMS app with a ready-to-send message containing '
              'your location to your trusted contacts. You press send. '
              'If a fresh location is unavailable, the last known location '
              'is used and its age is shown. Location permission is asked '
              'only when you use SOS.',
              style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
            ),
            const SizedBox(height: 8),
            Text(
              contactSummary,
              style: theme.textTheme.labelLarge?.copyWith(color: onCard),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStartSos,
                style: FilledButton.styleFrom(
                  backgroundColor: colours.error,
                  foregroundColor: colours.onError,
                  minimumSize: const Size(64, 60),
                ),
                icon: const Icon(Icons.sos),
                label: const Text('Start SOS'),
              ),
            ),
          ],
        ),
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
