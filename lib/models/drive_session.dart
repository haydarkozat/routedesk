class DriveSession {
  /// Sürekli sürüş süresi (dakika) - AB limitı 270 dk (4.5 saat)
  final int continuousDriveMinutes;

  /// Günlük toplam sürüş (dakika) - AB limiti 540 dk (9 saat)
  final int dailyDriveMinutes;

  /// Haftalık toplam sürüş (dakika) - AB limiti 3360 dk (56 saat)
  final int weeklyDriveMinutes;

  /// Günlük kalan sürüş (dakika)
  final int remainingDailyMinutes;

  /// Haftalık kalan sürüş (dakika)
  final int remainingWeeklyMinutes;

  /// Son dinlenme süresi (dakika)
  final int lastRestMinutes;

  /// Sürücü skoru (0-100)
  final int driveScore;

  /// Takoğraf durumu
  final TachographMode tachographMode;

  static const int continuousLimitMinutes = 270; // 4.5 saat
  static const int dailyLimitMinutes = 540; // 9 saat
  static const int weeklyLimitMinutes = 3360; // 56 saat
  static const int warningThresholdMinutes = 255; // 15 dk kala uyarı

  const DriveSession({
    required this.continuousDriveMinutes,
    required this.dailyDriveMinutes,
    required this.weeklyDriveMinutes,
    required this.remainingDailyMinutes,
    required this.remainingWeeklyMinutes,
    required this.lastRestMinutes,
    required this.driveScore,
    required this.tachographMode,
  });

  DriveSession copyWith({
    int? continuousDriveMinutes,
    int? dailyDriveMinutes,
    int? weeklyDriveMinutes,
    int? remainingDailyMinutes,
    int? remainingWeeklyMinutes,
    int? lastRestMinutes,
    int? driveScore,
    TachographMode? tachographMode,
  }) {
    return DriveSession(
      continuousDriveMinutes:
          continuousDriveMinutes ?? this.continuousDriveMinutes,
      dailyDriveMinutes: dailyDriveMinutes ?? this.dailyDriveMinutes,
      weeklyDriveMinutes: weeklyDriveMinutes ?? this.weeklyDriveMinutes,
      remainingDailyMinutes:
          remainingDailyMinutes ?? this.remainingDailyMinutes,
      remainingWeeklyMinutes:
          remainingWeeklyMinutes ?? this.remainingWeeklyMinutes,
      lastRestMinutes: lastRestMinutes ?? this.lastRestMinutes,
      driveScore: driveScore ?? this.driveScore,
      tachographMode: tachographMode ?? this.tachographMode,
    );
  }

  /// Sürekli sürüşün yüzdesi (0.0 - 1.0)
  double get continuousDrivePercent =>
      (continuousDriveMinutes / continuousLimitMinutes).clamp(0.0, 1.0);

  /// Günlük sürüşün yüzdesi
  double get dailyDrivePercent =>
      (dailyDriveMinutes / dailyLimitMinutes).clamp(0.0, 1.0);

  /// Haftalık sürüşün yüzdesi
  double get weeklyDrivePercent =>
      (weeklyDriveMinutes / weeklyLimitMinutes).clamp(0.0, 1.0);

  /// Zorunlu mola gerekiyor mu?
  bool get requiresBreak =>
      continuousDriveMinutes >= continuousLimitMinutes;

  /// 15 dakika içinde mola gerekecek mi?
  bool get breakWarning =>
      continuousDriveMinutes >= warningThresholdMinutes &&
      continuousDriveMinutes < continuousLimitMinutes;

  /// Sonraki molaya kalan dakika
  int get minutesToNextBreak =>
      (continuousLimitMinutes - continuousDriveMinutes).clamp(0, continuousLimitMinutes);

  String formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}dk';
    if (m == 0) return '${h}s';
    return '${h}s ${m}dk';
  }

  String get continuousDriveFormatted => formatMinutes(continuousDriveMinutes);
  String get dailyDriveFormatted => formatMinutes(dailyDriveMinutes);
  String get weeklyDriveFormatted => formatMinutes(weeklyDriveMinutes);
  String get remainingDailyFormatted => formatMinutes(remainingDailyMinutes);
  String get remainingWeeklyFormatted => formatMinutes(remainingWeeklyMinutes);
  String get minutesToNextBreakFormatted => formatMinutes(minutesToNextBreak);
}

enum TachographMode {
  suruyor, // Araç kullanıyor
  dinleniyor, // Dinleniyor
  bekliyor, // Diğer çalışma
  hazirlik, // Hazırlık/yükleme
}

extension TachographModeLabel on TachographMode {
  String get label {
    switch (this) {
      case TachographMode.suruyor:
        return 'Sürüyor';
      case TachographMode.dinleniyor:
        return 'Dinleniyor';
      case TachographMode.bekliyor:
        return 'Bekliyor';
      case TachographMode.hazirlik:
        return 'Hazırlık';
    }
  }
}
