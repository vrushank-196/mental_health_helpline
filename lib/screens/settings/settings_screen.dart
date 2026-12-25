import 'package:material_ui/material_ui.dart';

import '../../widgets/feature_preview.dart';

/// The Settings tab. Trusted contacts, privacy policy and data controls
/// are added along with the features that need them.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const FeaturePreview(
        intro:
            'Your privacy matters. In v1 your mood data and safety plan '
            'stay on this phone only. Community and login come in later '
            'versions.',
        items: <FeatureItem>[
          FeatureItem(
            icon: Icons.contact_phone_outlined,
            title: 'Trusted contacts',
            note:
                'The people you choose for SOS and your safety plan. '
                'Added with the safety plan and SOS.',
          ),
          FeatureItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy policy',
            note:
                'Plain-language explanation of what the app does and does '
                'not collect. Coming soon.',
          ),
          FeatureItem(
            icon: Icons.description_outlined,
            title: 'Disclaimer',
            note:
                'A clear note that this app is not therapy or an emergency '
                'service. Coming soon.',
          ),
          FeatureItem(
            icon: Icons.delete_outline,
            title: 'Delete my data',
            note:
                'Erase everything the app has saved on this phone. '
                'Coming soon.',
          ),
        ],
      ),
    );
  }
}
