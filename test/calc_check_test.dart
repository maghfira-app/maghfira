import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/services/prayer_calc.dart';

String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

void dump(String label, DateTime date, double lat, double lon,
    {PrayerCalc calc = const PrayerCalc()}) {
  final t = calc.timesFor(date: date, lat: lat, lon: lon);
  // ignore: avoid_print
  print('$label | fajr=${hhmm(t.fajr)} sunrise=${hhmm(t.sunrise)} '
      'dhuhr=${hhmm(t.dhuhr)} asr=${hhmm(t.asr)} maghrib=${hhmm(t.maghrib)} '
      'isha=${hhmm(t.isha)}');
}

void main() {
  test('prayer times dump', () {
    // ignore: avoid_print
    print('TZ=${DateTime.now().timeZoneName} '
        'offset=${DateTime.now().timeZoneOffset}');

    final now = DateTime.now();
    dump('ElMarg 30.15/31.33 today(${now.year}-${now.month}-${now.day})',
        now, 30.15, 31.33);
    dump('Alexandria 31.20/29.92 today', now, 31.2001, 29.9187);
    dump('Cairo 30.0444/31.2357 today', now, 30.0444, 31.2357);

    // حالات حدّية
    dump('zero coords', now, 0, 0);
    dump('lat only (lon=0)', now, 30.15, 0);
    dump('year end 2026-12-31', DateTime(2026, 12, 31, 12), 30.15, 31.33);
    dump('new year 2027-01-01', DateTime(2027, 1, 1, 12), 30.15, 31.33);
    // أيام تغيير التوقيت الصيفي في مصر ٢٠٢٦ (تقديري: آخر جمعة أبريل / آخر خميس أكتوبر)
    dump('DST start day 2026-04-24 00:30', DateTime(2026, 4, 24, 0, 30), 30.15,
        31.33);
    dump('DST start day 2026-04-24 23:30', DateTime(2026, 4, 24, 23, 30), 30.15,
        31.33);
    dump('DST end day 2026-10-29 00:30', DateTime(2026, 10, 29, 0, 30), 30.15,
        31.33);
    dump('DST end day 2026-10-29 23:30', DateTime(2026, 10, 29, 23, 30), 30.15,
        31.33);
    dump('winter 2026-12-14 12:00', DateTime(2026, 12, 14, 12), 30.15, 31.33);
    dump('summer 2026-07-14 12:00', DateTime(2026, 7, 14, 12), 30.15, 31.33);

    // طريقة أم القرى للمقارنة
    dump('ElMarg UmmAlQura', now, 30.15, 31.33, calc: PrayerCalc.ummAlQura);
    dump('ElMarg Hanafi asr', now, 30.15, 31.33, calc: PrayerCalc.hanafi);
  });
}
