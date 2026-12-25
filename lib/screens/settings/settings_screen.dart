import 'package:material_ui/material_ui.dart';

import '../../models/trusted_contact.dart';
import '../../services/trusted_contacts_store.dart';
import '../../widgets/feature_preview.dart';
import 'contact_form_dialog.dart';

/// The Settings tab.
///
/// Step "trusted contacts": add, edit and delete up to 3 trusted contacts.
/// They are stored only on this phone. The other settings arrive in later
/// steps.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.contactsStore});

  final TrustedContactsStore contactsStore;

  Future<void> _addContact(BuildContext context) async {
    final ContactFormResult? result = await showDialog<ContactFormResult>(
      context: context,
      builder: (BuildContext context) => const ContactFormDialog(),
    );
    if (result == null) {
      return;
    }
    await contactsStore.add(name: result.name, phone: result.phone);
  }

  Future<void> _editContact(
    BuildContext context,
    TrustedContact contact,
  ) async {
    final ContactFormResult? result = await showDialog<ContactFormResult>(
      context: context,
      builder: (BuildContext context) =>
          ContactFormDialog(initialContact: contact),
    );
    if (result == null) {
      return;
    }
    await contactsStore.update(
      TrustedContact(id: contact.id, name: result.name, phone: result.phone),
    );
  }

  Future<void> _deleteContact(
    BuildContext context,
    TrustedContact contact,
  ) async {
    final ColorScheme colours = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove trusted contact?'),
          content: Text(
            '${contact.name} (${contact.phone}) will be removed from this '
            'phone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: colours.error,
                foregroundColor: colours.onError,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await contactsStore.remove(contact.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: contactsStore,
        builder: (BuildContext context, Widget? child) {
          final List<TrustedContact> contacts = contactsStore.contacts;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              Text(
                'Trusted contacts',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Up to ${TrustedContactsStore.maxContacts} people who will '
                'get your SOS message. Saved only on this phone and never '
                'uploaded.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colours.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (contacts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.people_outline,
                          color: colours.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No trusted contacts yet. Add at least one so '
                            'SOS can prepare a message for them.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colours.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final TrustedContact contact in contacts) ...<Widget>[
                  _ContactCard(
                    contact: contact,
                    onEdit: () => _editContact(context, contact),
                    onDelete: () => _deleteContact(context, contact),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 4),
              FilledButton.icon(
                onPressed: contactsStore.canAddMore
                    ? () => _addContact(context)
                    : null,
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(
                  contactsStore.canAddMore
                      ? 'Add trusted contact'
                      : 'Maximum of ${TrustedContactsStore.maxContacts} '
                            'contacts reached',
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'More settings',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const FeatureCard(
                item: FeatureItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  note:
                      'Plain-language explanation of what the app does and '
                      'does not collect. Coming soon.',
                ),
              ),
              const SizedBox(height: 12),
              const FeatureCard(
                item: FeatureItem(
                  icon: Icons.description_outlined,
                  title: 'Disclaimer',
                  note:
                      'A clear note that this app is not therapy or an '
                      'emergency service. Coming soon.',
                ),
              ),
              const SizedBox(height: 12),
              const FeatureCard(
                item: FeatureItem(
                  icon: Icons.delete_outline,
                  title: 'Delete my data',
                  note:
                      'Erase your trusted contacts and everything else saved '
                      'on this phone. Coming soon.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One saved trusted contact, with edit and delete buttons.
class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  final TrustedContact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colours = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: colours.primaryContainer,
              foregroundColor: colours.onPrimaryContainer,
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    contact.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.phone,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colours.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit ${contact.name}',
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Delete ${contact.name}',
              icon: Icon(Icons.delete_outline, color: colours.error),
            ),
          ],
        ),
      ),
    );
  }
}
