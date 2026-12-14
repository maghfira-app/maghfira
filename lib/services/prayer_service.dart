import 'dart:convert';

import '../core/arabic.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/models.dart';

/// مواقيت الصلاة من واجهة AlAdhan مع تخزين آخر نتيجة للعمل بدون إنترنت.
class PrayerService {
  PrayerService(this._prefs);

  final SharedPreferences _prefs;
  static const String _base = 'https://api.aladhan.com/v1/timings';

  String _cacheKey(DateTime day, double lat, double lon) =>
      'prayer:${day.year}-${day.month}-${day.day}:'
      '${lat.toStringAsFixed(3)}:${lon.toStringAsFixed(3)}';

  Future<PrayerTimes> timesFor({
    required DateTime day,
    required double lat,
    required double lon,
  }) async {
    final key = _cacheKey(day, lat, lon);
    final cached = _prefs.getString(key);
    if (cached != null) {
      final parsed = _fromJson(jsonDecode(cached) as Map<String, dynamic>, day);
      if (parsed != null) return parsed;
    }
    final url = Uri.parse('$_base/${day.day.toString().padLeft(2, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-${day.year}'
        '?latitude=$lat&longitude=$lon&method=5');
    final res = await http.get(url).timeout(const Duration(seconds: 5));
    if (res.statusCode != 200) {
      throw Exception('تعذّر جلب المواقيت (${res.statusCode})');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final result = _fromJson(data, day);
    if (result == null) throw Exception('بيانات المواقيت غير مكتملة');
    await _prefs.setString(key, jsonEncode(data));
    return result;
  }

  PrayerTimes? _fromJson(Map<String, dynamic> data, DateTime day) {
    try {
      final t = data['timings'] as Map<String, dynamic>;
      DateTime at(String field) {
        final raw = (t[field] as String).split(' ').first;
        final parts = raw.split(':');
        return DateTime(day.year, day.month, day.day,
            int.parse(parts[0]), int.parse(parts[1]));
      }

      var hd = day.day, hm = day.month, hy = day.year;
      final hijri = data['date']?['hijri'];
      if (hijri is Map && hijri['day'] != null) {
        hd = int.tryParse(hijri['day'].toString()) ?? hd;
        hm = int.tryParse((hijri['month']?['number'] ?? hm).toString()) ?? hm;
        hy = int.tryParse((hijri['year'] ?? hy).toString()) ?? hy;
      }
      if (hd < 1 || hd > 30 || hm < 1 || hm > 12 || hy < 1300) {
        final t = tabularHijri(day);
        hd = t.$1;
        hm = t.$2;
        hy = t.$3;
      }
      return PrayerTimes(
        fajr: at('Fajr'),
        sunrise: at('Sunrise'),
        dhuhr: at('Dhuhr'),
        asr: at('Asr'),
        maghrib: at('Maghrib'),
        isha: at('Isha'),
        hijriDay: hd,
        hijriMonth: hm,
        hijriYear: hy,
      );
    } catch (_) {
      return null;
    }
  }
}

/// مدن للاختيار، تُجلب من نفس الواجهة.
class CityOption {
  final String name;
  final String country;
  final double lat;
  final double lon;
  const CityOption(this.name, this.country, this.lat, this.lon);
}

Future<List<CityOption>> fetchCities(String country) async {
  final url = Uri.parse('https://api.aladhan.com/v1/cities?country=$country');
  final res = await http.get(url).timeout(const Duration(seconds: 5));
  if (res.statusCode != 200) return const [];
  final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  final list = body['data'] as List<dynamic>;
  return list
      .map((e) {
        final m = e as Map<String, dynamic>;
        return CityOption(
          (m['city'] ?? '').toString(),
          country,
          double.tryParse((m['latitude'] ?? '').toString()) ?? 0,
          double.tryParse((m['longitude'] ?? '').toString()) ?? 0,
        );
      })
      .where((c) => c.name.isNotEmpty && c.lat != 0 && c.lon != 0)
      .toList();
}
