import 'dart:math' as math;

import '../core/models.dart';

/// حساب مواقيت الصلاة على الجهاز (بدون شبكة).
///
/// الطريقة: الحساب الفلكي المعتاد (زاوية الشمس + معادلة الزمن)، بزوايا
/// الهيئة المصرية العامة للمساحة (الفجر ١٩.٥° والعشاء ١٧.٥°)، ومذهب
/// الإمام الشافعي للعصر (ظل مثل الشيء)، ومعالجة خطوط العرض العالية
/// بتقسيم الليل بالنِّسب عند تعذّر الزاوية.
class PrayerCalc {
  const PrayerCalc({
    this.fajrAngle = 19.5,
    this.ishaAngle = 17.5,
    this.asrFactor = 1.0,
    this.maghribMinutesAfterSunset = 0,
  });

  final double fajrAngle;
  final double ishaAngle;
  final double asrFactor;
  final int maghribMinutesAfterSunset;

  /// مذهب الحنفي: ظل مثلَي الشيء.
  static const PrayerCalc hanafi = PrayerCalc(asrFactor: 2.0);

  /// أم القرى: الفجر ١٨.٥° والعشاء بعد المغرب بـ٩٠ دقيقة.
  static const PrayerCalc ummAlQura =
      PrayerCalc(fajrAngle: 18.5, ishaAngle: 0, maghribMinutesAfterSunset: 0);

  static double _deg(double r) => r * 180.0 / math.pi;
  static double _rad(double d) => d * math.pi / 180.0;

  /// اليوم اليولياني.
  static double julianDay(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  /// معادلة الزمن بالدقائق وميل الشمس بالدرجات.
  static (double, double) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = (357.529 + 0.98560028 * d) % 360;
    final q = (280.459 + 0.98564736 * d) % 360;
    final l = (q + 1.915 * math.sin(_rad(g)) + 0.020 * math.sin(_rad(2 * g))) %
        360;
    final e = 23.439 - 0.00000036 * d;
    final ra = _deg(math.atan2(math.cos(_rad(e)) * math.sin(_rad(l)),
            math.cos(_rad(l)))) /
        15.0;
    var eqTime = q / 15.0 - ra;
    // توحيد الفرق في نطاق ٢٤ ساعة.
    eqTime = ((eqTime + 12) % 24) - 12;
    final decl = _deg(math.asin(math.sin(_rad(e)) * math.sin(_rad(l))));
    return (eqTime, decl);
  }

  /// الوقت بالدقائق من منتصف الليل المحلي لزاوية ارتفاع معيّنة.
  static double? _timeForAngle({
    required double angle,
    required double lat,
    required double decl,
    required double dhuhr,
    bool beforeDhuhr = true,
  }) {
    final cosH = (math.sin(_rad(-angle)) -
            math.sin(_rad(lat)) * math.sin(_rad(decl))) /
        (math.cos(_rad(lat)) * math.cos(_rad(decl)));
    if (cosH > 1 || cosH < -1) return null;
    final h = _deg(math.acos(cosH)) / 15.0;
    return beforeDhuhr ? dhuhr - h : dhuhr + h;
  }

  /// يرجع المواقيت بتوقيت الجهاز المحلي ليوم [date] عند الإحداثيات.
  PrayerTimes timesFor({
    required DateTime date,
    required double lat,
    required double lon,
  }) {
    final jd = julianDay(date.year, date.month, date.day) -
        lon / (15.0 * 24.0);
    final (eqTime, decl) = _sunPosition(jd);

    // الظهر: منتصف النهار الشمسي بالتوقيت المحلي.
    final tzOffset = date.timeZoneOffset.inMinutes / 60.0;
    final dhuhr = 12.0 + tzOffset - lon / 15.0 - eqTime;

    DateTime at(double minutes) {
      final base = DateTime(date.year, date.month, date.day);
      return base.add(Duration(minutes: (minutes * 60).round()));
    }

    final sunrise = _timeForAngle(
            angle: 0.833, lat: lat, decl: decl, dhuhr: dhuhr) ??
        dhuhr - 6;
    final sunset = _timeForAngle(
            angle: 0.833,
            lat: lat,
            decl: decl,
            dhuhr: dhuhr,
            beforeDhuhr: false) ??
        dhuhr + 6;

    // العصر: ظل بمقدار [asrFactor] من الشيء.
    final asrAngle =
        _deg(math.atan(1.0 / (asrFactor + math.tan(_rad((lat - decl).abs())))));
    // زاوية العصر ارتفاع موجب، والدالة بتستقبل زاوية الانخفاض، فبنقلب الإشارة.
    final asr = _timeForAngle(
            angle: -asrAngle,
            lat: lat,
            decl: decl,
            dhuhr: dhuhr,
            beforeDhuhr: false) ??
        dhuhr + 3.5;

    final night = 24.0 - (sunset - sunrise);

    var fajr = _timeForAngle(
        angle: fajrAngle, lat: lat, decl: decl, dhuhr: dhuhr);
    // خطوط العرض العالية: لو الزاوية مش بتحصل، نقسّم الليل بنسبة.
    fajr ??= sunrise - night * (fajrAngle / 60.0);

    double isha;
    if (ishaAngle <= 0) {
      isha = sunset + 90.0 / 60.0;
    } else {
      isha = _timeForAngle(
              angle: ishaAngle,
              lat: lat,
              decl: decl,
              dhuhr: dhuhr,
              beforeDhuhr: false) ??
          sunset + night * (ishaAngle / 60.0);
    }

    final maghrib = sunset + maghribMinutesAfterSunset / 60.0;

    return PrayerTimes(
      fajr: at(fajr),
      sunrise: at(sunrise),
      dhuhr: at(dhuhr),
      asr: at(asr),
      maghrib: at(maghrib),
      isha: at(isha),
      hijriDay: 0,
      hijriMonth: 0,
      hijriYear: 0,
    );
  }
}
