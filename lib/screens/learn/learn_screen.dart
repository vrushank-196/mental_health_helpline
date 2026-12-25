import 'package:material_ui/material_ui.dart';

import '../../widgets/feature_preview.dart';

/// The Learn tab: awareness articles and (in v2) the directory.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: const FeaturePreview(
        intro: 'Understand your mind a little better, and find help nearby.',
        items: <FeatureItem>[
          FeatureItem(
            icon: Icons.menu_book_outlined,
            title: 'Awareness articles',
            note:
                'Short, easy-to-read articles from official sources. '
                'Coming soon.',
          ),
          FeatureItem(
            icon: Icons.local_hospital_outlined,
            title: 'Counsellor and clinic directory',
            note: 'Verified entries with call and map links. Planned for v2.',
          ),
        ],
      ),
    );
  }
}
