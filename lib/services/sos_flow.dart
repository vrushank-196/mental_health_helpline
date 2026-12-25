import 'package:material_ui/material_ui.dart';

import '../models/trusted_contact.dart';
import '../screens/help/sos_countdown_dialog.dart';
import 'external_links.dart';
import 'location_service.dart';
import 'sos_message.dart';
import 'trusted_contacts_store.dart';

/// What the user picked in the "No trusted contacts yet" dialog.
enum _NoContactsAction { cancel, addContact, call112 }

/// What the user picked after the SOS countdown.
enum _SosShareAction { cancel, sms, whatsApp }

/// Opens the phone's dialer with [number] filled in. Never calls by itself.
Future<void> openDialer({
  required BuildContext context,
  required ExternalOpener openExternally,
  required String number,
}) async {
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
            'Could not open the dialer. Please dial $number manually.',
          ),
        ),
      );
  }
}

/// Runs the SOS flow shared by the Help tab and the "I need help now" screen:
/// cancellable countdown, high-accuracy location (with last-known fallback),
/// then SMS as the main action plus "Share on WhatsApp" for one chosen
/// contact. Nothing is called or sent automatically.
Future<void> startSosFlow({
  required BuildContext context,
  required TrustedContactsStore contactsStore,
  required LocationService locationService,
  required ExternalOpener openExternally,
  required VoidCallback onOpenSettings,
}) async {
  final List<TrustedContact> contacts = contactsStore.contacts;
  if (contacts.isEmpty) {
    await _showNoContactsDialog(
      context: context,
      openExternally: openExternally,
      onOpenSettings: onOpenSettings,
    );
    return;
  }

  // 1. Cancellable countdown. Nothing happens if the user cancels.
  final bool? goAhead = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => const SosCountdownDialog(seconds: 5),
  );
  if (goAhead != true || !context.mounted) {
    return;
  }

  // 2. Get the current location. This is the only place the app ever
  //    asks for location permission — and only after the user confirmed.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => const _FindingLocationDialog(),
  );

  DeviceLocation? location;
  try {
    location = await locationService.currentLocation();
  } catch (_) {
    location = null;
  }

  // 2b. If no fresh fix could be found, use the phone's last known location
  //     and include its age so the recipient knows it may be out of date.
  if (location == null) {
    try {
      location = await locationService.lastKnownLocation();
    } catch (_) {
      location = null;
    }
  }

  if (!context.mounted) {
    return;
  }
  // Close the "Getting your location..." dialog.
  Navigator.of(context, rootNavigator: true).pop();

  final String message = buildSosMessage(
    latitude: location?.latitude,
    longitude: location?.longitude,
    accuracy: location?.accuracy,
    recordedAt: location?.recordedAt,
  );

  // 3. SMS stays the main SOS action. Also offer WhatsApp for one chosen
  //    contact. Nothing is sent automatically in either app.
  final _SosShareAction? action = await showDialog<_SosShareAction>(
    context: context,
    builder: (BuildContext dialogContext) => _SosShareDialog(
      contacts: contacts,
      onSms: () => Navigator.of(dialogContext).pop(_SosShareAction.sms),
      onCancel: () => Navigator.of(dialogContext).pop(_SosShareAction.cancel),
      openWhatsApp: (TrustedContact contact) async {
        try {
          return await openExternally(
            whatsAppUri(phone: contact.phone, body: message),
          );
        } catch (_) {
          return false;
        }
      },
    ),
  );

  if (action == null || action == _SosShareAction.cancel || !context.mounted) {
    return;
  }

  if (action == _SosShareAction.whatsApp) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Your WhatsApp is open with the SOS message. Press send to '
            'send it.',
          ),
        ),
      );
    return;
  }

  // Main action: open the SMS app with all trusted contacts and the ready
  // message. The user presses send themselves.
  final Uri link = smsUri(
    recipients: contacts.map((TrustedContact c) => c.phone).toList(),
    body: message,
  );

  bool opened = false;
  try {
    opened = await openExternally(link);
  } catch (_) {
    opened = false;
  }

  if (!context.mounted) {
    return;
  }

  if (opened) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Your SMS app is open with the SOS message. Press send to '
            'send it.',
          ),
        ),
      );
  } else {
    await _showSmsFailedDialog(
      context: context,
      message: message,
      openExternally: openExternally,
    );
  }
}

Future<void> _showNoContactsDialog({
  required BuildContext context,
  required ExternalOpener openExternally,
  required VoidCallback onOpenSettings,
}) async {
  final _NoContactsAction? action = await showDialog<_NoContactsAction>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ThemeData theme = Theme.of(dialogContext);
      return AlertDialog(
        icon: Icon(Icons.people_outline, color: theme.colorScheme.error),
        title: const Text('No trusted contacts yet'),
        content: const Text(
          'SOS opens a ready-to-send SMS with your location to your trusted '
          'contacts. Add at least one contact in Settings first.\n\n'
          'If you are in danger right now, call 112.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_NoContactsAction.cancel),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_NoContactsAction.addContact),
            child: const Text('Add contact'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_NoContactsAction.call112),
            child: const Text('Call 112'),
          ),
        ],
      );
    },
  );

  if (!context.mounted) {
    return;
  }

  switch (action) {
    case _NoContactsAction.addContact:
      onOpenSettings();
    case _NoContactsAction.call112:
      await openDialer(
        context: context,
        openExternally: openExternally,
        number: '112',
      );
    case _NoContactsAction.cancel:
    case null:
      break;
  }
}

Future<void> _showSmsFailedDialog({
  required BuildContext context,
  required String message,
  required ExternalOpener openExternally,
}) async {
  final ThemeData theme = Theme.of(context);
  final bool? call = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Could not open your SMS app'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'No app on this phone could open the message. You can '
                'select and copy the text below and send it yourself.',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(message),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Call 112'),
          ),
        ],
      );
    },
  );

  if (call == true && context.mounted) {
    await openDialer(
      context: context,
      openExternally: openExternally,
      number: '112',
    );
  }
}

/// Lets the user choose the main SMS action (all trusted contacts) or share
/// the same message on WhatsApp with one chosen trusted contact.
///
/// If WhatsApp cannot open, this dialog stays up and shows a friendly message
/// so the SMS option is still available.
class _SosShareDialog extends StatefulWidget {
  const _SosShareDialog({
    required this.contacts,
    required this.onSms,
    required this.onCancel,
    required this.openWhatsApp,
  });

  final List<TrustedContact> contacts;
  final VoidCallback onSms;
  final VoidCallback onCancel;

  /// Opens the WhatsApp link for one contact. Returns false if it cannot open.
  final Future<bool> Function(TrustedContact) openWhatsApp;

  @override
  State<_SosShareDialog> createState() => _SosShareDialogState();
}

class _SosShareDialogState extends State<_SosShareDialog> {
  late TrustedContact _selected;
  String? _whatsAppError;
  bool _openingWhatsApp = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.contacts.first;
  }

  Future<void> _shareOnWhatsApp() async {
    setState(() {
      _openingWhatsApp = true;
      _whatsAppError = null;
    });
    final bool opened = await widget.openWhatsApp(_selected);
    if (!mounted) {
      return;
    }
    if (opened) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(_SosShareAction.whatsApp);
      }
      return;
    }
    setState(() {
      _openingWhatsApp = false;
      _whatsAppError = 'Could not open WhatsApp. You can still use SMS.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return PopScope(
      canPop: true,
      child: AlertDialog(
        title: const Text('Share your SOS'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'SMS opens a ready-to-send message to all your trusted '
                'contacts. You press send.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: widget.onSms,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 60),
                ),
                icon: const Icon(Icons.sms_outlined),
                label: const Text('Open SMS to all contacts'),
              ),
              const SizedBox(height: 16),
              Text(
                'Or share on WhatsApp with one contact',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colours.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              RadioGroup<TrustedContact>(
                groupValue: _selected,
                onChanged: (TrustedContact? value) {
                  if (value != null) {
                    setState(() => _selected = value);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final TrustedContact contact in widget.contacts)
                      RadioListTile<TrustedContact>(
                        value: contact,
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        title: Text(contact.name),
                        subtitle: Text(contact.phone),
                      ),
                  ],
                ),
              ),
              if (_whatsAppError != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  _whatsAppError!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colours.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _openingWhatsApp ? null : _shareOnWhatsApp,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 56),
                ),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Share on WhatsApp'),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: widget.onCancel,
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

/// Shown on top of the screen while SOS waits for a GPS fix.
class _FindingLocationDialog extends StatelessWidget {
  const _FindingLocationDialog();

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: <Widget>[
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            SizedBox(width: 20),
            Expanded(child: Text('Getting your location...')),
          ],
        ),
      ),
    );
  }
}
