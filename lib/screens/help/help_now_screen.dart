import 'package:material_ui/material_ui.dart';

import '../../models/trusted_contact.dart';
import '../../services/external_links.dart';
import '../../services/location_service.dart';
import '../../services/sos_flow.dart';
import '../../services/trusted_contacts_store.dart';

void _doNothing() {}

/// The "I need help now" calm screen, opened in one tap from Home.
///
/// SAFETY: short, calm wording only; no chatbot, no mention of self-harm
/// methods, no invented phone numbers. All wording is pending counsellor
/// review before release. Everything works offline, without login; the dialer
/// and SMS app open pre-filled and the user presses call/send themselves.
class HelpNowScreen extends StatelessWidget {
  const HelpNowScreen({
    super.key,
    required this.contactsStore,
    this.locationService = const GeolocatorLocationService(),
    this.openExternally = launchExternally,
    this.onOpenSettings = _doNothing,
  });

  /// Trusted contacts saved on this phone (used for calling and SOS).
  final TrustedContactsStore contactsStore;

  /// How the current location is found for SOS. Tests pass a fake.
  final LocationService locationService;

  /// How dialer and SMS links are opened. Tests pass a fake.
  final ExternalOpener openExternally;

  /// Goes to Settings so the user can save a trusted contact.
  final VoidCallback onOpenSettings;

  Future<void> _callNumber(BuildContext context, String number) => openDialer(
        context: context,
        openExternally: openExternally,
        number: number,
      );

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
      appBar: AppBar(title: const Text('I need help now')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: contactsStore,
          builder: (BuildContext context, Widget? child) {
            final List<TrustedContact> contacts = contactsStore.contacts;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: <Widget>[
                Text(
                  'Take one slow breath. You are not alone.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap a button to reach someone. Works offline, without '
                  'login. Nothing is called or sent until you press call or '
                  'send.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colours.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _BigActionButton(
                  icon: Icons.phone_in_talk,
                  title: 'Call 14416',
                  subtitle: 'Tele-MANAS mental health helpline',
                  onTap: () => _callNumber(context, '14416'),
                ),
                const SizedBox(height: 12),
                _BigActionButton(
                  icon: Icons.warning_amber,
                  title: 'Call 112',
                  subtitle: 'Emergency services',
                  isUrgent: true,
                  onTap: () => _callNumber(context, '112'),
                ),
                const SizedBox(height: 12),
                if (contacts.isEmpty) ...<Widget>[
                  Card(
                    color: colours.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'No trusted contact saved yet.',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Add one in Settings to call them or send an SOS.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colours.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: onOpenSettings,
                            child: const Text('Add trusted contact'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...<Widget>[
                  for (final TrustedContact contact in contacts) ...<Widget>[
                    _BigActionButton(
                      icon: Icons.person,
                      title: 'Call ${contact.name}',
                      subtitle: '${contact.phone} - opens your dialer',
                      onTap: () => _callNumber(context, contact.phone),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                _BigActionButton(
                  icon: Icons.sos,
                  title: 'SOS with location',
                  subtitle: 'Opens your SMS app with your location. You press send.',
                  isUrgent: true,
                  onTap: () => _startSos(context),
                ),
                const SizedBox(height: 24),
                Card(
                  color: colours.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'This app is not therapy, a diagnosis or an '
                          'emergency service.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colours.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Wording pending counsellor review.',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colours.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A large, easy-to-tap call or SOS button.
class _BigActionButton extends StatelessWidget {
  const _BigActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isUrgent = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;
    final Color background =
        isUrgent ? colours.errorContainer : colours.primaryContainer;
    final Color foreground =
        isUrgent ? colours.onErrorContainer : colours.onPrimaryContainer;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.fromHeight(80),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          alignment: Alignment.centerLeft,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
