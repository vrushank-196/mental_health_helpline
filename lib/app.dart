import 'package:material_ui/material_ui.dart';

import 'navigation/root_shell.dart';
import 'services/external_links.dart';
import 'services/math_stats_store.dart';
import 'services/location_service.dart';
import 'services/trusted_contacts_store.dart';
import 'theme/app_theme.dart';

/// The root of the app. It sets the app title, theme and first screen.
class MentalHealthApp extends StatelessWidget {
  const MentalHealthApp({
    super.key,
    required this.contactsStore,
    required this.mathStatsStore,
    this.locationService = const GeolocatorLocationService(),
    this.openExternally = launchExternally,
  });

  /// Trusted contacts loaded from this phone in `main.dart`.
  final TrustedContactsStore contactsStore;

  /// Private mental-math stats loaded from this phone in `main.dart`.
  final MathStatsStore mathStatsStore;

  /// Finds the current location for SOS. Tests pass a fake.
  final LocationService locationService;

  /// Opens dialer and SMS links. Tests pass a fake.
  final ExternalOpener openExternally;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mental Health Helpline',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: RootShell(
        contactsStore: contactsStore,
        mathStatsStore: mathStatsStore,
        locationService: locationService,
        openExternally: openExternally,
      ),
    );
  }
}
