import 'dart:math' as math;

import '../services/prayer_service.dart' show CityOption;

/// مدن مصرية بإحداثياتها، تُستخدم لو النت مقطوع أو البحث فشل.

const List<CityOption> kOfflineCities = [
  CityOption('القاهرة', 'Egypt', 30.0444, 31.2357),
  CityOption('المرج', 'Egypt', 30.1630, 31.3390),
  CityOption('مدينة نصر', 'Egypt', 30.0511, 31.3656),
  CityOption('مصر الجديدة', 'Egypt', 30.1000, 31.3400),
  CityOption('عين شمس', 'Egypt', 30.1300, 31.3100),
  CityOption('المعادي', 'Egypt', 29.9600, 31.2500),
  CityOption('حلوان', 'Egypt', 29.8500, 31.3300),
  CityOption('المقطم', 'Egypt', 30.0100, 31.2900),
  CityOption('السيدة زينب', 'Egypt', 30.0300, 31.2400),
  CityOption('شبرا', 'Egypt', 30.0900, 31.2400),
  CityOption('روض الفرج', 'Egypt', 30.0900, 31.2300),
  CityOption('الزاوية الحمراء', 'Egypt', 30.0900, 31.2700),
  CityOption('الشرابية', 'Egypt', 30.1000, 31.2600),
  CityOption('حدائق القبة', 'Egypt', 30.0900, 31.2800),
  CityOption('الوايلي', 'Egypt', 30.0700, 31.2700),
  CityOption('بولاق', 'Egypt', 30.0600, 31.2300),
  CityOption('منشية ناصر', 'Egypt', 30.0400, 31.2900),
  CityOption('الخليفة', 'Egypt', 30.0200, 31.2700),
  CityOption('القاهرة الجديدة', 'Egypt', 30.0300, 31.4700),
  CityOption('الشروق', 'Egypt', 30.1600, 31.6000),
  CityOption('العبور', 'Egypt', 30.2200, 31.4700),
  CityOption('٦ أكتوبر', 'Egypt', 29.9300, 30.9100),
  CityOption('الشيخ زايد', 'Egypt', 30.0100, 30.9700),
  CityOption('الهرم', 'Egypt', 29.9900, 31.1700),
  CityOption('فيصل', 'Egypt', 30.0000, 31.1600),
  CityOption('إمبابة', 'Egypt', 30.0800, 31.2000),
  CityOption('العجوزة', 'Egypt', 30.0500, 31.2000),
  CityOption('الدقي', 'Egypt', 30.0400, 31.2100),
  CityOption('المعصرة', 'Egypt', 29.9000, 31.2900),
  CityOption('١٥ مايو', 'Egypt', 29.9200, 31.3100),
  CityOption('الإسكندرية', 'Egypt', 31.2001, 29.9187),
  CityOption('الجيزة', 'Egypt', 30.0131, 31.2089),
  CityOption('شبرا الخيمة', 'Egypt', 30.1286, 31.2422),
  CityOption('بورسعيد', 'Egypt', 31.2653, 32.3019),
  CityOption('السويس', 'Egypt', 29.9668, 32.5498),
  CityOption('الإسماعيلية', 'Egypt', 30.6043, 32.2715),
  CityOption('المنصورة', 'Egypt', 31.0409, 31.3785),
  CityOption('طنطا', 'Egypt', 30.7865, 31.0004),
  CityOption('الزقازيق', 'Egypt', 30.5877, 31.5020),
  CityOption('دمنهور', 'Egypt', 31.0341, 30.4682),
  CityOption('كفر الشيخ', 'Egypt', 31.1107, 30.9388),
  CityOption('دمياط', 'Egypt', 31.4165, 31.8133),
  CityOption('بنها', 'Egypt', 30.4667, 31.1833),
  CityOption('شبين الكوم', 'Egypt', 30.5503, 31.0090),
  CityOption('الفيوم', 'Egypt', 29.3084, 30.8428),
  CityOption('بني سويف', 'Egypt', 29.0661, 31.0994),
  CityOption('المنيا', 'Egypt', 28.1099, 30.7503),
  CityOption('أسيوط', 'Egypt', 27.1809, 31.1837),
  CityOption('سوهاج', 'Egypt', 26.5591, 31.6957),
  CityOption('قنا', 'Egypt', 26.1551, 32.7160),
  CityOption('الأقصر', 'Egypt', 25.6872, 32.6396),
  CityOption('أسوان', 'Egypt', 24.0889, 32.8998),
  CityOption('الغردقة', 'Egypt', 27.2579, 33.8116),
  CityOption('شرم الشيخ', 'Egypt', 27.9158, 34.3300),
  CityOption('مرسى مطروح', 'Egypt', 31.3543, 27.2373),
];

/// أقرب مدينة من القائمة لإحداثيات معيّنة.
CityOption nearestCity(double lat, double lon) {
  CityOption best = kOfflineCities.first;
  var bestD = double.infinity;
  for (final c in kOfflineCities) {
    final dLat = (c.lat - lat) * math.pi / 180;
    final dLon = (c.lon - lon) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat * math.pi / 180) *
            math.cos(c.lat * math.pi / 180) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final d = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    if (d < bestD) {
      bestD = d;
      best = c;
    }
  }
  return best;
}
