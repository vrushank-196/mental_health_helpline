/// Builds the text of the SOS SMS.
///
/// When a location is known, the message contains the coordinates and a
/// Google Maps link. When it is not (latitude or longitude is null), the
/// message still asks for help and clearly says the location could not be
/// found. The user always presses send in their own SMS app.
String buildSosMessage({double? latitude, double? longitude}) {
  const String opening = 'SOS: I need help right now. This is an emergency.';

  if (latitude == null || longitude == null) {
    return '$opening\n\n'
        'My location could not be found (location is turned off or '
        'unavailable). Please call me or come to where I am.';
  }

  final String lat = latitude.toStringAsFixed(6);
  final String lng = longitude.toStringAsFixed(6);
  final String mapLink =
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  return '$opening\n\n'
      'My location: $lat, $lng\n'
      'Map: $mapLink\n\n'
      'Please call me or come to this location.';
}
