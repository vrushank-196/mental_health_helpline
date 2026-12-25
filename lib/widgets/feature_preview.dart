import 'package:material_ui/material_ui.dart';

/// One row in a "what is coming" list.
class FeatureItem {
  const FeatureItem({
    required this.icon,
    required this.title,
    required this.note,
  });

  final IconData icon;
  final String title;
  final String note;
}

/// A single "coming soon" card, so screens that mix real features and
/// upcoming ones (such as Help) can use the same look.
class FeatureCard extends StatelessWidget {
  const FeatureCard({super.key, required this.item, this.onTap});

  final FeatureItem item;

  /// When set, the card is tappable (for features that are now built).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(item.icon, color: theme.colorScheme.primary, size: 28),
        title: Text(
          item.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(item.note),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// A simple list used by the Tools, Learn and Settings tabs while their
/// features are still being built. Each feature gets its own screen in the
/// steps that follow.
class FeaturePreview extends StatelessWidget {
  const FeaturePreview({super.key, required this.intro, required this.items});

  final String intro;
  final List<FeatureItem> items;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length + 1,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              intro,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return FeatureCard(item: items[index - 1]);
      },
    );
  }
}
