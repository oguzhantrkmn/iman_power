import 'package:adhan_dart/adhan_dart.dart';

/// İmanPower — Prayer Time Service
/// On-device prayer time calculation using adhan_dart
class PrayerTimeService {
  PrayerTimeService._();
  static final PrayerTimeService instance = PrayerTimeService._();

  /// Calculate prayer times for a given date and location
  PrayerTimesResult calculatePrayerTimes({
    required double latitude,
    required double longitude,
    required DateTime date,
    String calculationMethod = 'turkey',
    String madhab = 'hanafi',
  }) {
    try {
      final coordinates = Coordinates(latitude, longitude);
      final params = _getCalculationParams(calculationMethod, madhab);
      final prayerTimes = PrayerTimes(
        coordinates: coordinates,
        date: date,
        calculationParameters: params,
      );

      return PrayerTimesResult(
        fajr: prayerTimes.fajr?.toLocal(),
        sunrise: prayerTimes.sunrise?.toLocal(),
        dhuhr: prayerTimes.dhuhr?.toLocal(),
        asr: prayerTimes.asr?.toLocal(),
        maghrib: prayerTimes.maghrib?.toLocal(),
        isha: prayerTimes.isha?.toLocal(),
        fajrTomorrow: prayerTimes.fajrAfter?.toLocal(),
        date: date,
        isValid: true,
      );
    } catch (e) {
      return PrayerTimesResult.invalid(date: date);
    }
  }

  /// Get the current prayer and next prayer
  CurrentPrayerInfo getCurrentPrayer(PrayerTimesResult times) {
    final now = DateTime.now();
    final prayers = [
      _PrayerEntry('İmsak', 'Fajr', times.fajr),
      _PrayerEntry('Güneş', 'Sunrise', times.sunrise),
      _PrayerEntry('Öğle', 'Dhuhr', times.dhuhr),
      _PrayerEntry('İkindi', 'Asr', times.asr),
      _PrayerEntry('Akşam', 'Maghrib', times.maghrib),
      _PrayerEntry('Yatsı', 'Isha', times.isha),
    ];

    String currentPrayer = 'Yatsı';
    String nextPrayer = 'İmsak';
    DateTime? nextPrayerTime = times.fajr;
    Duration? timeRemaining;

    bool found = false;
    for (int i = 0; i < prayers.length; i++) {
      if (prayers[i].time != null && now.isBefore(prayers[i].time!)) {
        nextPrayer = prayers[i].nameTr;
        nextPrayerTime = prayers[i].time;
        if (i > 0) {
          currentPrayer = prayers[i - 1].nameTr;
        } else {
          currentPrayer = 'Yatsı';
        }
        found = true;
        break;
      }
    }

    if (!found) {
      currentPrayer = 'Yatsı';
      nextPrayer = 'İmsak';
      nextPrayerTime = times.fajrTomorrow ?? times.fajr?.add(const Duration(days: 1));
    }

    if (nextPrayerTime != null) {
      timeRemaining = nextPrayerTime.difference(now);
      if (timeRemaining.isNegative) {
        timeRemaining = Duration.zero;
      }
    }

    return CurrentPrayerInfo(
      currentPrayer: currentPrayer,
      nextPrayer: nextPrayer,
      nextPrayerTime: nextPrayerTime,
      timeRemaining: timeRemaining ?? Duration.zero,
    );
  }

  /// Calculate prayer times for multiple days
  List<PrayerTimesResult> calculateWeek({
    required double latitude,
    required double longitude,
    required DateTime startDate,
    String calculationMethod = 'turkey',
    String madhab = 'hanafi',
  }) {
    return List.generate(7, (i) {
      final date = startDate.add(Duration(days: i));
      return calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: date,
        calculationMethod: calculationMethod,
        madhab: madhab,
      );
    });
  }

  CalculationParameters _getCalculationParams(String method, String madhab) {
    CalculationParameters params;
    switch (method) {
      case 'turkey':
        params = CalculationMethodParameters.turkiye();
        break;
      case 'mwl':
        params = CalculationMethodParameters.muslimWorldLeague();
        break;
      case 'egyptian':
        params = CalculationMethodParameters.egyptian();
        break;
      case 'umm_al_qura':
        params = CalculationMethodParameters.ummAlQura();
        break;
      case 'karachi':
        params = CalculationMethodParameters.karachi();
        break;
      case 'tehran':
        params = CalculationMethodParameters.tehran();
        break;
      case 'north_america':
        params = CalculationMethodParameters.northAmerica();
        break;
      case 'singapore':
        params = CalculationMethodParameters.singapore();
        break;
      case 'kuwait':
        params = CalculationMethodParameters.kuwait();
        break;
      case 'qatar':
        params = CalculationMethodParameters.qatar();
        break;
      default:
        params = CalculationMethodParameters.turkiye();
    }

    params.madhab =
        madhab == 'hanafi' ? Madhab.hanafi : Madhab.shafi;

    return params;
  }
}

/// Prayer times for a single day
class PrayerTimesResult {
  final DateTime? fajr;
  final DateTime? sunrise;
  final DateTime? dhuhr;
  final DateTime? asr;
  final DateTime? maghrib;
  final DateTime? isha;
  final DateTime? fajrTomorrow;
  final DateTime date;
  final bool isValid;

  PrayerTimesResult({
    this.fajr,
    this.sunrise,
    this.dhuhr,
    this.asr,
    this.maghrib,
    this.isha,
    this.fajrTomorrow,
    required this.date,
    this.isValid = true,
  });

  factory PrayerTimesResult.invalid({required DateTime date}) {
    return PrayerTimesResult(date: date, isValid: false);
  }

  /// Returns all prayers as a map
  Map<String, DateTime?> toMap() => {
    'İmsak': fajr,
    'Güneş': sunrise,
    'Öğle': dhuhr,
    'İkindi': asr,
    'Akşam': maghrib,
    'Yatsı': isha,
  };
}

/// Info about current and next prayer
class CurrentPrayerInfo {
  final String currentPrayer;
  final String nextPrayer;
  final DateTime? nextPrayerTime;
  final Duration timeRemaining;

  CurrentPrayerInfo({
    required this.currentPrayer,
    required this.nextPrayer,
    required this.nextPrayerTime,
    required this.timeRemaining,
  });
}

class _PrayerEntry {
  final String nameTr;
  final String nameEn;
  final DateTime? time;

  _PrayerEntry(this.nameTr, this.nameEn, this.time);
}
