import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/services/prayer_calc.dart';

void main() {
  test('القاهرة ١٤ ديسمبر ٢٠٢٦ — مقارنة بالهيئة المصرية', () {
    // القيم المرجعية من api.aladhan (method=5 الهيئة المصرية) لنفس اليوم.
    const ref = {
      'Fajr': '05:10',
      'Sunrise': '06:43',
      'Dhuhr': '11:50',
      'Asr': '14:38',
      'Maghrib': '16:57',
      'Isha': '18:20',
    };
    final t = const PrayerCalc().timesFor(
      date: DateTime(2026, 12, 14),
      lat: 30.0444,
      lon: 31.2357,
    );
    String hm(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    int mins(String s) {
      final p = s.split(':').map(int.parse).toList();
      return p[0] * 60 + p[1];
    }

    final got = {
      'Fajr': hm(t.fajr),
      'Sunrise': hm(t.sunrise),
      'Dhuhr': hm(t.dhuhr),
      'Asr': hm(t.asr),
      'Maghrib': hm(t.maghrib),
      'Isha': hm(t.isha),
    };
    // ignore: avoid_print
    print('computed: $got');
    for (final k in ref.keys) {
      final diff = (mins(got[k]!) - mins(ref[k]!)).abs();
      expect(diff <= 3, isTrue,
          reason: '$k: حسبنا ${got[k]} والمرجع ${ref[k]}');
    }
  });
}
