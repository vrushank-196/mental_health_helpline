import 'package:material_ui/material_ui.dart';

/// The Home tab: the urgent help button, daily check-in and shortcuts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenTab,
    required this.onOpenHelpNow,
  });

  /// Lets Home jump to another tab. 0 = Home, 1 = Help, 2 = Tools,
  /// 3 = Learn, 4 = Settings.
  final ValueChanged<int> onOpenTab;

  /// Opens the "I need help now" calm screen in one tap.
  final VoidCallback onOpenHelpNow;

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mental Health Helpline')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Text(
              'You are not alone.',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Reach support quickly and look after your wellbeing every day.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colours.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),

            // The biggest, most visible button on the screen: urgent help.
            FilledButton.icon(
              onPressed: onOpenHelpNow,
              style: FilledButton.styleFrom(
                backgroundColor: colours.error,
                foregroundColor: colours.onError,
                minimumSize: const Size.fromHeight(88),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                textStyle: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              icon: const Icon(Icons.sos, size: 34),
              label: const Text('I need help now'),
            ),
            const SizedBox(height: 10),
            Text(
              'If you are in immediate danger, call 112.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colours.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Quick actions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.phone_in_talk_outlined,
                    title: 'Helplines',
                    subtitle: 'Numbers you can call',
                    onTap: () => onOpenTab(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.mood_outlined,
                    title: 'Daily check-in',
                    subtitle: 'How are you feeling?',
                    onTap: () => _showComingSoon(
                      context,
                      'Daily check-in arrives in Step 7.',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Honest and clear: the app is a support tool, not a medical one.
            Card(
              color: colours.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.info_outline, color: colours.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This app is not therapy, a diagnosis or an emergency '
                        'service. In an emergency, call 112.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colours.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tappable card used for the shortcuts on the Home tab.
class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colours.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: colours.onPrimaryContainer, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colours.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
