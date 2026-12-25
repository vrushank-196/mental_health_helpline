import 'package:material_ui/material_ui.dart';

import '../../widgets/feature_preview.dart';

/// The Help tab. In later steps each item below becomes a working feature.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: const FeaturePreview(
        intro:
            'Support, one tap away. These features are being built step '
            'by step and work offline without any login.',
        items: <FeatureItem>[
          FeatureItem(
            icon: Icons.phone_in_talk_outlined,
            title: 'Helplines',
            note:
                'Tele-MANAS, emergency 112 and your college counsellor. '
                'Coming soon.',
          ),
          FeatureItem(
            icon: Icons.favorite_outline,
            title: 'I need help now',
            note:
                'A calm screen with call buttons and your trusted contact. '
                'Coming soon.',
          ),
          FeatureItem(
            icon: Icons.shield_outlined,
            title: 'Safety plan',
            note:
                'Your warning signs, coping steps, people to call and safe '
                'places. Coming soon.',
          ),
          FeatureItem(
            icon: Icons.location_on_outlined,
            title: 'SOS with location',
            note:
                'A ready-to-send SMS with your location to your trusted '
                'contacts. Coming soon.',
          ),
          FeatureItem(
            icon: Icons.medical_services_outlined,
            title: 'Ambulance (108)',
            note: 'Opens your phone dialer with 108. Coming soon.',
          ),
        ],
      ),
    );
  }
}
