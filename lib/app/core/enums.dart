/// İmanPower — Shared Enums

/// Calculation methods for prayer times
enum CalculationMethod {
  turkey('Diyanet İşleri Başkanlığı', 'turkey'),
  muslimWorldLeague('Muslim World League', 'mwl'),
  egyptian('Egyptian General Authority', 'egyptian'),
  ummAlQura('Umm al-Qura University', 'umm_al_qura'),
  karachi('University of Karachi', 'karachi'),
  tehran('Institute of Geophysics, Tehran', 'tehran'),
  northAmerica('ISNA', 'north_america'),
  singapore('Singapore', 'singapore'),
  kuwait('Kuwait', 'kuwait'),
  qatar('Qatar', 'qatar');

  final String displayName;
  final String key;
  const CalculationMethod(this.displayName, this.key);
}

/// Madhab (juristic school) for Asr time
enum Madhab {
  hanafi('Hanefi', 'hanafi'),
  shafi('Şâfiî', 'shafi');

  final String displayName;
  final String key;
  const Madhab(this.displayName, this.key);
}

/// Prayer type
enum PrayerType {
  fajr('İmsak', 'Fajr'),
  sunrise('Güneş', 'Sunrise'),
  dhuhr('Öğle', 'Dhuhr'),
  asr('İkindi', 'Asr'),
  maghrib('Akşam', 'Maghrib'),
  isha('Yatsı', 'Isha');

  final String displayNameTr;
  final String displayNameEn;
  const PrayerType(this.displayNameTr, this.displayNameEn);
}

/// Time of day segment for atmospheric UI changes
enum TimeOfDay {
  earlyMorning, // 04:00 - 06:59
  morning,      // 07:00 - 11:59
  afternoon,    // 12:00 - 15:59
  evening,      // 16:00 - 18:59
  night,        // 19:00 - 03:59
}

/// Navigation tabs
enum AppTab {
  home,
  prayerTimes,
  dhikr,
  content,
  settings,
}

/// Content card types
enum ContentType {
  dua('Dua'),
  ayet('Ayet'),
  hadis('Hadis'),
  inspiration('İlham');

  final String displayName;
  const ContentType(this.displayName);
}

/// Reflection mood tags
enum MoodTag {
  grateful('Şükür', '🤲'),
  peaceful('Huzur', '☮️'),
  hopeful('Umut', '🌟'),
  thoughtful('Düşünceli', '💭'),
  motivated('Motivasyon', '💪'),
  calm('Sakin', '🧘'),
  seeking('Arayış', '🔍'),
  content('Memnun', '😊');

  final String displayName;
  final String emoji;
  const MoodTag(this.displayName, this.emoji);
}

/// Notification type
enum NotificationType {
  silent('Sessiz'),
  normal('Normal'),
  adhan('Ezan Sesi');

  final String displayName;
  const NotificationType(this.displayName);
}
