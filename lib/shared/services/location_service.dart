import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

/// İmanPower — Location Service
/// Handles location permissions and position retrieval
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Position? _lastKnownPosition;

  Position? get lastKnownPosition => _lastKnownPosition;

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check current permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get current position with comprehensive error handling
  Future<LocationResult> getCurrentPosition() async {
    try {
      // Check service
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult.error(LocationError.serviceDisabled);
      }

      // Check permission
      var permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationResult.error(LocationError.permissionDenied);
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationResult.error(LocationError.permissionDeniedForever);
      }

      // Get position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          distanceFilter: 1000, // 1km
        ),
      );

      _lastKnownPosition = position;
      return LocationResult.success(position);
    } catch (e) {
      // Try last known
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        _lastKnownPosition = lastKnown;
        return LocationResult.success(lastKnown);
      }
      return LocationResult.error(LocationError.unknown, message: e.toString());
    }
  }

  /// Get last known position (no new GPS request)
  Future<Position?> getLastKnownPosition() async {
    if (_lastKnownPosition != null) return _lastKnownPosition;
    return await Geolocator.getLastKnownPosition();
  }
}

/// Result wrapper for location operations
class LocationResult {
  final Position? position;
  final LocationError? error;
  final String? message;
  final bool isSuccess;

  LocationResult.success(this.position)
      : error = null,
        message = null,
        isSuccess = true;

  LocationResult.error(this.error, {this.message})
      : position = null,
        isSuccess = false;
}

/// Location error types
enum LocationError {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

/// Default city data for manual fallback
class DefaultCity {
  final String name;
  final double latitude;
  final double longitude;
  final String timezone;

  const DefaultCity(this.name, this.latitude, this.longitude, this.timezone);

  static const List<DefaultCity> cities = [
    DefaultCity('İstanbul', 41.0082, 28.9784, 'Europe/Istanbul'),
    DefaultCity('Ankara', 39.9334, 32.8597, 'Europe/Istanbul'),
    DefaultCity('İzmir', 38.4237, 27.1428, 'Europe/Istanbul'),
    DefaultCity('Bursa', 40.1885, 29.0610, 'Europe/Istanbul'),
    DefaultCity('Antalya', 36.8969, 30.7133, 'Europe/Istanbul'),
    DefaultCity('Konya', 37.8667, 32.4833, 'Europe/Istanbul'),
    DefaultCity('Trabzon', 41.0027, 39.7168, 'Europe/Istanbul'),
    DefaultCity('Diyarbakır', 37.9144, 40.2306, 'Europe/Istanbul'),
    DefaultCity('Samsun', 41.2867, 36.33, 'Europe/Istanbul'),
    DefaultCity('Gaziantep', 37.0662, 37.3833, 'Europe/Istanbul'),
    DefaultCity('Mekke', 21.4225, 39.8262, 'Asia/Riyadh'),
    DefaultCity('Medine', 24.4672, 39.6024, 'Asia/Riyadh'),
    DefaultCity('Berlin', 52.5200, 13.4050, 'Europe/Berlin'),
    DefaultCity('Londra', 51.5074, -0.1278, 'Europe/London'),
    DefaultCity('Paris', 48.8566, 2.3522, 'Europe/Paris'),
    DefaultCity('New York', 40.7128, -74.0060, 'America/New_York'),
  ];
}
