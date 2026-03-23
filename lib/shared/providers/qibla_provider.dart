import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'location_provider.dart';

// Mekke'nin koordinatları (Kabe)
const double _meccaLatitude = 21.422487;
const double _meccaLongitude = 39.826206;

// Retrieves bearing to Qibla based on current device coordinates
final qiblaDirectionProvider = Provider<double>((ref) {
  final pos = ref.watch(currentPositionProvider);
  return Geolocator.bearingBetween(
    pos.latitude, pos.longitude,
    _meccaLatitude, _meccaLongitude,
  );
});

// Streams hardware compass events to the UI
final compassStreamProvider = StreamProvider<CompassEvent>((ref) {
  return FlutterCompass.events!;
});
