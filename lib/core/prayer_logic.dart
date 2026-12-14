import 'models.dart';

/// الصلاة القادمة بالنسبة لوقت [now]. لو انتهى اليوم تُعاد صلاة الفجر غدًا.
PrayerEntry nextPrayer(PrayerTimes times, DateTime now) {
  for (final p in times.prayers) {
    if (p.at.isAfter(now)) return p;
  }
  return PrayerEntry('الفجر', times.fajr.add(const Duration(days: 1)));
}

/// الصلاة الحالية (التي دخل وقتها).
PrayerEntry currentPrayer(PrayerTimes times, DateTime now) {
  var cur = times.prayers.first;
  for (final p in times.prayers) {
    if (!p.at.isAfter(now)) cur = p;
  }
  return cur;
}

Duration until(PrayerEntry entry, DateTime now) {
  final d = entry.at.difference(now);
  return d.isNegative ? Duration.zero : d;
}

/// نسبة تقدّم اليوم بين الفجر وفجر الغد.
double dayProgress(PrayerTimes times, DateTime now) {
  final start = times.fajr;
  final end = times.fajr.add(const Duration(days: 1));
  final total = end.difference(start).inSeconds;
  if (total <= 0) return 0;
  final passed = now.difference(start).inSeconds;
  return (passed / total).clamp(0.0, 1.0);
}
