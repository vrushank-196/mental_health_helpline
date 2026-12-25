import 'package:geolocator/geolocator.dart';

/// A latitude/longitude pair returned by [LocationService].
class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.recordedAt,
  });

  final double latitude;
  final double longitude;

  /// Horizontal accuracy of a fresh fix, in metres. Null for a cached fix.
  final double? accuracy;

  /// When this position was recorded, or null for a fresh fix.
  final DateTime? recordedAt;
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

  /// Returns the phone's last known (cached) location, or null if there is
  /// none. Used only when [currentLocation] fails. It does not ask for
  /// permission or start GPS, but its timestamp may be old.
  Future<DeviceLocation?> lastKnownLocation();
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

      // Ask the phone for a high-accuracy fix (network + GPS where available).
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      );
    } catch (_) {
      // Timeout, GPS turned off mid-way, etc. SOS still tries the last known
      // location, and otherwise continues without a location.
      return null;
    }
  }

  @override
  Future<DeviceLocation?> lastKnownLocation() async {
    try {
      final Position? position = await Geolocator.getLastKnownPosition();
      if (position == null) {
        return null;
      }
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        recordedAt: position.timestamp,
      );
    } catch (_) {
      return null;
    }
  }
}
