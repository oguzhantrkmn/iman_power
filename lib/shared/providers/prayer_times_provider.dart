import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/prayer_time_service.dart';
import 'location_provider.dart';

// Settings for prayer time calculation
final prayerCalculationSettingsProvider = StateProvider<Map<String, String>>((ref) {
  // Can be loaded from SharedPreferences later
  return {
    'method': 'turkey',
    'madhab': 'hanafi',
  };
});

// Selected Date for Prayer Times Screen
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// Provides prayer times for a specific date
final prayerTimesProvider = Provider.family<PrayerTimesResult, DateTime>((ref, date) {
  final pos = ref.watch(currentPositionProvider);
  final settings = ref.watch(prayerCalculationSettingsProvider);

  return PrayerTimeService.instance.calculatePrayerTimes(
    latitude: pos.latitude,
    longitude: pos.longitude,
    date: date,
    calculationMethod: settings['method']!,
    madhab: settings['madhab']!,
  );
});

final todayPrayerTimesProvider = Provider<PrayerTimesResult>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  
  final todayTimes = ref.watch(prayerTimesProvider(today));

  // Eğer şu anki saat yatsı vaktinden sonraysa ve yatsı atlanmışsa, 
  // artık kullanıcıyı yarının saatleri ile yüzleştir.
  if (todayTimes.isha != null && now.isAfter(todayTimes.isha!)) {
    final tomorrow = today.add(const Duration(days: 1));
    return ref.watch(prayerTimesProvider(tomorrow));
  }
  
  return todayTimes;
});

// Provides live ticker for current/next prayer info
final currentPrayerInfoProvider = StreamProvider<CurrentPrayerInfo>((ref) async* {
  final todayTimes = ref.watch(todayPrayerTimesProvider);

    yield PrayerTimeService.instance.getCurrentPrayer(todayTimes);
    yield* Stream.periodic(const Duration(seconds: 1), (_) {
      return PrayerTimeService.instance.getCurrentPrayer(todayTimes);
    });
});
