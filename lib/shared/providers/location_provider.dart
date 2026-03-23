import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/location_service.dart';

// Provides the current location result
final locationProvider = FutureProvider<LocationResult>((ref) async {
  return await LocationService.instance.getCurrentPosition();
});

// Provides the best known location (fallback to Istanbul if completely absent)
final currentPositionProvider = Provider<Position>((ref) {
  // Watch the future provider fully so changes rebuild dependent UI
  final asyncLoc = ref.watch(locationProvider).value;
  
  final pos = asyncLoc?.position ?? LocationService.instance.lastKnownPosition;
  if (pos != null) return pos;

  // Fallback default city (Istanbul)
  final defaultCity = DefaultCity.cities.first;
  return Position(
    longitude: defaultCity.longitude,
    latitude: defaultCity.latitude,
    timestamp: DateTime.now(),
    accuracy: 100,
    altitude: 0,
    heading: 0,
    speed: 0,
    speedAccuracy: 0,
    altitudeAccuracy: 0,
    headingAccuracy: 0,
  );
});

final cityStringProvider = FutureProvider<String>((ref) async {
  final asyncLoc = ref.watch(locationProvider).value;
  final pos = asyncLoc?.position ?? LocationService.instance.lastKnownPosition;
  if (pos == null) return 'Mevcut Konum';

  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
    if (placemarks.isNotEmpty) {
      final place = placemarks.first;
      String district = place.subAdministrativeArea ?? place.locality ?? '';
      String city = place.administrativeArea ?? '';
      
      if (district.isNotEmpty && city.isNotEmpty && district != city) {
        return '$district / $city';
      } else if (city.isNotEmpty) {
        return city;
      } else if (district.isNotEmpty) {
        return district;
      }
    }
  } catch (e) {}

  return 'Mevcut Konum';
});

// Provides current city name reactive directly to sync interface
final currentCityNameProvider = Provider<String>((ref) {
  return ref.watch(cityStringProvider).value ?? 'Konum Bulunuyor...';
});
