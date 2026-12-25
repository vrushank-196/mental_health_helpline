import 'package:material_ui/material_ui.dart';

import '../../widgets/feature_preview.dart';

/// The Tools tab: breathing, mental math and (in v2) sounds and games.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: const FeaturePreview(
        intro:
            'Small things that may help you feel steadier. These tools are '
            'being built step by step.',
        items: <FeatureItem>[
          FeatureItem(
            icon: Icons.air,
            title: 'Breathing and grounding',
            note: 'Guided exercises with a timer. Coming soon.',
          ),
          FeatureItem(
            icon: Icons.calculate_outlined,
            title: 'Mental math',
            note:
                'Timed or untimed rounds, levels and personal streaks. '
                'Coming soon.',
          ),
          FeatureItem(
            icon: Icons.headphones_outlined,
            title: 'Binaural beats',
            note: 'Optional sound modes with a timer. Planned for v2.',
          ),
          FeatureItem(
            icon: Icons.extension_outlined,
            title: 'Anti-stress games',
            note: 'One or two simple relaxing games. Planned for v2.',
          ),
        ],
      ),
    );
  }
}
