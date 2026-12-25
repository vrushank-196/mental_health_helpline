import 'package:material_ui/material_ui.dart';

import 'navigation/root_shell.dart';
import 'theme/app_theme.dart';

/// The root of the app. It sets the app title, theme and first screen.
class MentalHealthApp extends StatelessWidget {
  const MentalHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mental Health Helpline',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const RootShell(),
    );
  }
}
