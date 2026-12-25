/// A person the user trusts to contact in a crisis.
///
/// Trusted contacts are saved only on this phone (never uploaded).
class TrustedContact {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.phone,
  });

  final String id;
  final String name;

  /// Stored in a clean format: optional leading "+" followed by digits.
  final String phone;

  Map<String, Object?> toJson() {
    return <String, Object?>{'id': id, 'name': name, 'phone': phone};
  }

  factory TrustedContact.fromJson(Map<String, Object?> json) {
    return TrustedContact(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }
}

/// Removes spaces, dashes and brackets from a typed phone number and keeps
/// digits plus a leading "+" (for country code). Example:
/// `"+91 98765-43210"` becomes `"+919876543210"`.
String cleanPhoneNumber(String input) {
  final String trimmed = input.trim();
  final bool hasPlus = trimmed.startsWith('+');
  final String digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  return '${hasPlus ? '+' : ''}$digits';
}

final RegExp _validPhoneNumber = RegExp(r'^\+?[0-9]{10,15}$');

/// Returns a friendly error message for the contact form, or null if the
/// phone number looks valid (10 to 15 digits, optional leading "+").
String? validatePhoneNumber(String? input) {
  final String cleaned = cleanPhoneNumber(input ?? '');
  if (cleaned.replaceAll('+', '').isEmpty) {
    return 'Enter a phone number.';
  }
  if (!_validPhoneNumber.hasMatch(cleaned)) {
    return 'Enter 10 to 15 digits. You can start with +91 for India.';
  }
  return null;
}

/// Returns a friendly error message for the contact form, or null if the
/// name is fine.
String? validateContactName(String? input) {
  final String name = (input ?? '').trim();
  if (name.isEmpty) {
    return 'Enter a name.';
  }
  if (name.length > 40) {
    return 'Keep the name under 40 characters.';
  }
  return null;
}
