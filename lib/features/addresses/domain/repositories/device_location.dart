import '../entities/location_fix.dart';

/// The device's own position, behind the permission the shopper grants.
abstract interface class DeviceLocation {
  /// Null when the shopper has not allowed the app to use their location.
  Future<LocationFix?> current();
}
