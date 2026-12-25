import 'package:material_ui/material_ui.dart';

import '../../services/math_stats_store.dart';
import '../../widgets/feature_preview.dart';
import 'tool_routes.dart';

/// The Tools tab: offline exercises and small games.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key, required this.mathStatsStore});

  final MathStatsStore mathStatsStore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            'Small things that may help you feel steadier. All work offline '
            'without login.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FeatureCard(
            item: const FeatureItem(
              icon: Icons.air,
              title: 'Breathing and grounding',
              note: 'Guided breathing timer and 5-4-3-2-1 senses exercise.',
            ),
            onTap: () => openTool(
              context,
              ToolId.breathing,
              mathStatsStore: mathStatsStore,
            ),
          ),
          const SizedBox(height: 12),
          FeatureCard(
            item: const FeatureItem(
              icon: Icons.spa_outlined,
              title: 'Grounding (5-4-3-2-1)',
              note: 'Notice your surroundings, one sense at a time.',
            ),
            onTap: () => openTool(
              context,
              ToolId.grounding,
              mathStatsStore: mathStatsStore,
            ),
          ),
          const SizedBox(height: 12),
          FeatureCard(
            item: const FeatureItem(
              icon: Icons.calculate_outlined,
              title: 'Mental math',
              note:
                  'Easy to hard rounds, timed or untimed, with a private '
                  'streak.',
            ),
            onTap: () => openTool(
              context,
              ToolId.mentalMath,
              mathStatsStore: mathStatsStore,
            ),
          ),
          const SizedBox(height: 12),
          const FeatureCard(
            item: FeatureItem(
              icon: Icons.headphones_outlined,
              title: 'Binaural beats',
              note: 'Optional sound modes with a timer. Planned for v2.',
            ),
          ),
          const SizedBox(height: 12),
          FeatureCard(
            item: const FeatureItem(
              icon: Icons.extension_outlined,
              title: 'Anti-stress toys',
              note:
                  'Bubble pop, fidget switches, spinner and drawing pad, '
                  'plus a link to Antistress by JindoBlu (has ads).',
            ),
            onTap: () => openTool(
              context,
              ToolId.antiStress,
              mathStatsStore: mathStatsStore,
            ),
          ),
        ],
      ),
    );
  }
}
