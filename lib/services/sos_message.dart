/// Builds the text of the SOS SMS.
///
/// When a location is known, the message contains the coordinates and a
/// Google Maps link. When it is not (latitude or longitude is null), the
/// message still asks for help and clearly says the location could not be
/// found. The user always presses send in their own SMS app.
///
/// If the coordinates came from the phone's last known location rather than a
/// fresh GPS fix, pass [recordedAt] so the message says it is approximate and
/// how old it is. For a fresh high-accuracy fix, pass [accuracy] in metres.
String buildSosMessage({
  double? latitude,
  double? longitude,
  double? accuracy,
  DateTime? recordedAt,
  DateTime? now,
}) {
  const String opening = 'SOS: I need help right now. This is an emergency.';

  if (latitude == null || longitude == null) {
    return '$opening\n\n'
        'My location could not be found (location is turned off or '
        'unavailable). Please call me or come to where I am.';
  }

  final String lat = latitude.toStringAsFixed(6);
  final String lng = longitude.toStringAsFixed(6);
  final String mapLink = 'https://maps.google.com/?q=$lat,$lng';

  final String locationLine = switch (recordedAt != null) {
    true => 'Last known location (approximate, '
        '${describeLocationAge(now ?? DateTime.now(), recordedAt!)}; '
        'you may have moved since): $lat, $lng\n',
    false when accuracy != null =>
      'My location (accurate to about ${accuracy.round()} m): $lat, $lng\n',
    false => 'My location: $lat, $lng\n',
  };

  return '$opening\n\n'
      '$locationLine'
      'Map: $mapLink\n\n'
      'Please call me or come to this location.';
}

/// Describes the age of a cached location in plain words, for the SMS text.
String describeLocationAge(DateTime now, DateTime recordedAt) {
  Duration age = now.difference(recordedAt);
  if (age.isNegative) {
    age = Duration.zero;
  }
  final int seconds = age.inSeconds;
  final int minutes = age.inMinutes;
  final int hours = age.inHours;
  final int days = age.inDays;

  if (days >= 1) {
    return days == 1 ? 'about 1 day old' : 'about $days days old';
  }
  if (hours >= 1) {
    return hours == 1 ? 'about 1 hour old' : 'about $hours hours old';
  }
  if (minutes >= 1) {
    return minutes == 1 ? 'about 1 minute old' : 'about $minutes minutes old';
  }
  return seconds < 5 ? 'a few seconds old' : 'about $seconds seconds old';
}
