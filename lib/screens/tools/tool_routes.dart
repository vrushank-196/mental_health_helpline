import 'package:material_ui/material_ui.dart';

import '../../services/external_links.dart';
import '../../services/math_stats_store.dart';
import 'anti_stress_screen.dart';
import 'breathing_screen.dart';
import 'grounding_screen.dart';
import 'mental_math_screen.dart';

/// Tools available from the Tools tab and from daily check-in suggestions.
enum ToolId {
  breathing,
  grounding,
  mentalMath,
  antiStress,
}

/// Opens the screen for [id] on a new route.
Future<void> openTool(
  BuildContext context,
  ToolId id, {
  required MathStatsStore mathStatsStore,
  ExternalOpener openExternally = launchExternally,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => switch (id) {
        ToolId.breathing => const BreathingScreen(),
        ToolId.grounding => const GroundingScreen(),
        ToolId.mentalMath => MentalMathScreen(statsStore: mathStatsStore),
        ToolId.antiStress =>
          AntiStressScreen(openExternally: openExternally),
      },
    ),
  );
}
