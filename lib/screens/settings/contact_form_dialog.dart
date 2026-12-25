import 'package:material_ui/material_ui.dart';

import '../../models/trusted_contact.dart';

/// What the user typed into [ContactFormDialog].
class ContactFormResult {
  const ContactFormResult({required this.name, required this.phone});

  final String name;

  /// Already cleaned with [cleanPhoneNumber].
  final String phone;
}

/// A small form to add a new trusted contact or edit an existing one.
///
/// Pops with a [ContactFormResult] when the user saves, or with null when
/// they cancel.
class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({super.key, this.initialContact});

  /// Null when adding a new contact; the contact being edited otherwise.
  final TrustedContact? initialContact;

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  bool get _isEditing => widget.initialContact != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialContact?.name ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialContact?.phone ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      ContactFormResult(
        name: _nameController.text.trim(),
        phone: cleanPhoneNumber(_phoneController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AlertDialog(
      title: Text(_isEditing ? 'Edit trusted contact' : 'Add trusted contact'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Amma',
                  border: OutlineInputBorder(),
                ),
                validator: validateContactName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: 'e.g. 98765 43210',
                  helperText: 'Include +91 and the country code if abroad.',
                  border: OutlineInputBorder(),
                ),
                validator: validatePhoneNumber,
              ),
              const SizedBox(height: 12),
              Text(
                'Saved only on this phone.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(_isEditing ? 'Save changes' : 'Save'),
        ),
      ],
    );
  }
}
