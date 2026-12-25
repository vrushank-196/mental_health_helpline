/// A phone number shown in the Helplines list.
class Helpline {
  const Helpline({
    required this.id,
    required this.name,
    required this.description,
    this.number,
    this.isPlaceholder = false,
  }) : assert(
         number != null || isPlaceholder,
         'Only placeholder helplines may have no number',
       );

  final String id;
  final String name;
  final String description;

  /// The number exactly as shown to the user. Null for a placeholder.
  final String? number;

  /// True when the real number is not confirmed yet.
  final bool isPlaceholder;

  /// The number to open in the dialer (digits only, plus a leading "+" if
  /// present), or null if there is no confirmed number yet.
  String? get dialNumber {
    final String? value = number;
    if (value == null) {
      return null;
    }
    return value.replaceAll(RegExp(r'[^0-9+]'), '');
  }
}

/// The confirmed helplines from the project brief.
///
/// SAFETY: never add a number here unless it comes from the brief or the
/// developer has confirmed it. Anything unconfirmed stays a placeholder.
const List<Helpline> kHelplines = <Helpline>[
  Helpline(
    id: 'tele_manas_14416',
    name: 'Tele-MANAS',
    number: '14416',
    description: 'National mental health helpline. Tap to open your dialer.',
  ),
  Helpline(
    id: 'tele_manas_tollfree',
    name: 'Tele-MANAS (toll-free)',
    number: '1-800-891-4416',
    description: 'Toll-free mental health helpline. Tap to open your dialer.',
  ),
  Helpline(
    id: 'emergency_112',
    name: 'Emergency',
    number: '112',
    description:
        'For immediate danger. Police, fire and ambulance emergency number.',
  ),
  Helpline(
    id: 'college_counsellor',
    name: 'College counsellor',
    description:
        'Placeholder: the counsellor\'s number will be added here once '
        'your college confirms it.',
    isPlaceholder: true,
  ),
];
