/// İmanPower — Application Constants
class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'İmanPower';
  static const String appTagline = 'Manevi Yön Panelin';
  static const String appVersion = '1.0.0';

  // ── Animation Durations ──
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animVerySlow = Duration(milliseconds: 800);

  // ── Layout ──
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 16.0;
  static const double paddingLG = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 28.0;
  static const double radiusFull = 100.0;

  // ── Prayer Times ──
  static const List<String> prayerNames = [
    'İmsak',
    'Güneş',
    'Öğle',
    'İkindi',
    'Akşam',
    'Yatsı',
  ];

  static const List<String> prayerNamesEn = [
    'Fajr',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  // ── Default Settings ──
  static const String defaultCalculationMethod = 'turkey';
  static const String defaultMadhab = 'hanafi';
  static const String defaultLanguage = 'tr';

  // ── Hive Box Names ──
  static const String settingsBox = 'settings';
  static const String cacheBox = 'cache';
  static const String prayerTimesBox = 'prayer_times';
  static const String dhikrBox = 'dhikr';
  static const String reflectionsBox = 'reflections';

  // ── SharedPreferences Keys ──
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keySelectedCity = 'selected_city';
  static const String keyLatitude = 'latitude';
  static const String keyLongitude = 'longitude';
  static const String keyCalculationMethod = 'calculation_method';
  static const String keyMadhab = 'madhab';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // ── Supabase Tables ──
  static const String tableProfiles = 'profiles';
  static const String tableUserPreferences = 'user_preferences';
  static const String tablePrayerSettings = 'prayer_settings';
  static const String tableReflections = 'reflections';
  static const String tableDhikrPresets = 'dhikr_presets';
  static const String tableDhikrSessions = 'dhikr_sessions';
  static const String tableContentCards = 'content_cards';
  static const String tableUserFavorites = 'user_favorites';
  static const String tableNotificationPreferences = 'notification_preferences';
  static const String tableConsistencySnapshots = 'consistency_snapshots';
}
