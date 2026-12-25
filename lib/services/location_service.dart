import 'package:geolocator/geolocator.dart';

/// A latitude/longitude pair returned by [LocationService].
class DeviceLocation {
  const DeviceLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Gets the phone's current location for SOS.
///
/// This is an interface so tests can pass a fake and never touch real GPS.
abstract class LocationService {
  /// Returns the current location, or null when location is switched off,
  /// permission is not given, or a fix cannot be found.
  ///
  /// Only call this after the user has started SOS, because it may show the
  /// system location permission prompt.
  Future<DeviceLocation?> currentLocation();
}

/// The real implementation, using the geolocator package.
///
/// The app declares only foreground location permission
/// (ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION). Android asks the user
/// the first time [currentLocation] runs — never at app startup.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<DeviceLocation?> currentLocation() async {
    try {
      final bool locationServiceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (!locationServiceEnabled) {
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      // Timeout, GPS turned off mid-way, etc. SOS still continues without
      // the location: the SMS then says the location could not be found.
      return null;
    }
  }
}
