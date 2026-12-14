import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/core/arabic.dart';
import 'package:maghfira/core/khatma_logic.dart';
import 'package:maghfira/core/models.dart';
import 'package:maghfira/core/prayer_logic.dart';
import 'package:maghfira/core/qibla.dart';

PrayerTimes sampleTimes(DateTime day) => PrayerTimes(
      fajr: DateTime(day.year, day.month, day.day, 5, 16),
      sunrise: DateTime(day.year, day.month, day.day, 6, 49),
      dhuhr: DateTime(day.year, day.month, day.day, 11, 54),
      asr: DateTime(day.year, day.month, day.day, 14, 40),
      maghrib: DateTime(day.year, day.month, day.day, 16, 59),
      isha: DateTime(day.year, day.month, day.day, 18, 23),
      hijriDay: 3,
      hijriMonth: 7,
      hijriYear: 1448,
    );

void main() {
  group('arabic', () {
    test('converts digits', () {
      expect(arNum(123), '١٢٣');
      expect(arClock(5, 16), '٥:١٦ ص');
      expect(arClock(5, 6), '٥:٠٦ ص');
    });

    test('plural phrases', () {
      expect(hoursPhrase(1), 'ساعة');
      expect(hoursPhrase(2), 'ساعتين');
      expect(hoursPhrase(3), '٣ ساعات');
      expect(hoursPhrase(11), '١١ ساعة');
      expect(minutesPhrase(2), 'دقيقتين');
      expect(minutesPhrase(45), '٤٥ دقيقة');
    });

    test('remaining phrase', () {
      expect(remainingPhrase(const Duration(hours: 3, minutes: 57)),
          'باقي ٣ ساعات و٥٧ دقيقة');
      expect(remainingPhrase(const Duration(minutes: 5)), 'باقي ٥ دقائق');
      expect(remainingPhrase(Duration.zero), 'حان الآن');
    });

    test('hijri label', () {
      expect(hijriLabel(3, 7, 1448), '٣ رجب ١٤٤٨هـ');
    });
  });

  group('prayer logic', () {
    final day = DateTime(2026, 12, 12);
    final times = sampleTimes(day);

    test('next prayer after midnight is fajr', () {
      final p = nextPrayer(times, DateTime(2026, 12, 12, 1, 20));
      expect(p.name, 'الفجر');
      expect(until(p, DateTime(2026, 12, 12, 1, 20)),
          const Duration(hours: 3, minutes: 56));
    });

    test('next prayer after asr is maghrib', () {
      expect(nextPrayer(times, DateTime(2026, 12, 12, 15, 0)).name, 'المغرب');
    });

    test('after isha rolls to next fajr', () {
      final p = nextPrayer(times, DateTime(2026, 12, 12, 23, 30));
      expect(p.name, 'الفجر');
      expect(p.at.day, 13);
    });

    test('current prayer tracks entered time', () {
      expect(currentPrayer(times, DateTime(2026, 12, 12, 12, 30)).name, 'الظهر');
      expect(currentPrayer(times, DateTime(2026, 12, 12, 4, 0)).name, 'الفجر');
    });
  });

  group('qibla', () {
    test('alexandria bearing is around 135 degrees', () {
      final b = qiblaBearing(31.2001, 29.9187);
      expect(b, closeTo(135.4, 0.5));
      expect(bearingLabel(b), 'جنوب شرق');
    });

    test('cairo and london bearings match known values', () {
      expect(qiblaBearing(30.0444, 31.2357), closeTo(136.1, 1.0));
      expect(qiblaBearing(51.5074, -0.1278), closeTo(119.0, 1.0));
    });
  });

  group('khatma', () {
    test('30 days covers all pages without gaps', () {
      final plan = KhatmaPlan(
          totalDays: 30, startDate: DateTime(2026, 12, 10), pagesRead: 40);
      var next = 1;
      for (var d = 1; d <= 30; d++) {
        final day = plan.dayPlan(d);
        expect(day.fromPage, next);
        next = day.toPage + 1;
      }
      expect(next, 605);
    });

    test('uneven split distributes remainder', () {
      final plan = KhatmaPlan(
          totalDays: 7, startDate: DateTime(2026, 12, 10), pagesRead: 0);
      final total = List.generate(7, (i) => plan.dayPlan(i + 1).pages)
          .fold<int>(0, (a, b) => a + b);
      expect(total, 604);
      expect(plan.dayPlan(1).pages, greaterThanOrEqualTo(plan.dayPlan(7).pages));
    });

    test('current day and progress', () {
      final plan = KhatmaPlan(
          totalDays: 30, startDate: DateTime(2026, 12, 10), pagesRead: 40);
      expect(plan.currentDay(DateTime(2026, 12, 12, 1, 0)), 3);
      expect(plan.daysDone, 1);
      expect(plan.progress, closeTo(40 / 604, 1e-9));
      expect(plan.isFinished(DateTime(2027, 1, 9)), true);
    });
  });
}

void mainCounts() {}
