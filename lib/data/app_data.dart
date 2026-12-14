import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/models.dart';

/// يحمّل بيانات التطبيق من ملفات الأصول مرة واحدة.
class AppData {
  AppData._();
  static final AppData instance = AppData._();

  bool _loaded = false;
  bool get isLoaded => _loaded;

  late Map<int, List<String>> quran;
  late List<Surah> surahs;
  late List<Juz> juz;
  late List<QuranPage> pages;
  late List<DhikrChapter> adhkar;
  late List<Reciter> reciters;
  late List<AdhanOption> adhan;
  late Map<String, dynamic> adhkarSource;

  Future<void> load() async {
    if (_loaded) return;
    final q = jsonDecode(await rootBundle.loadString('assets/data/quran.json'))
        as Map<String, dynamic>;
    quran = q.map((k, v) =>
        MapEntry(int.parse(k), (v as List).map((e) => e as String).toList()));

    final s = jsonDecode(await rootBundle.loadString('assets/data/surahs.json'))
        as List<dynamic>;
    surahs = s.map((e) => Surah.fromJson(e as Map<String, dynamic>)).toList();

    final j = jsonDecode(await rootBundle.loadString('assets/data/juz.json'))
        as List<dynamic>;
    juz = j.map((e) => Juz.fromJson(e as Map<String, dynamic>)).toList();

    final p = jsonDecode(await rootBundle.loadString('assets/data/pages.json'))
        as List<dynamic>;
    pages = p.map((e) => QuranPage.fromJson(e as Map<String, dynamic>)).toList();

    final a = jsonDecode(await rootBundle.loadString('assets/data/adhkar.json'))
        as Map<String, dynamic>;
    adhkarSource = a['source'] as Map<String, dynamic>;
    adhkar = (a['chapters'] as List)
        .map((e) => DhikrChapter.fromJson(e as Map<String, dynamic>))
        .toList();

    final ad = jsonDecode(await rootBundle.loadString('assets/data/adhan.json'))
        as Map<String, dynamic>;
    adhan = (ad['adhan'] as List)
        .map((e) => AdhanOption.fromJson(e as Map<String, dynamic>))
        .toList();

    final r = jsonDecode(await rootBundle.loadString('assets/data/reciters.json'))
        as Map<String, dynamic>;
    reciters = (r['reciters'] as List)
        .map((e) => Reciter.fromJson(e as Map<String, dynamic>))
        .toList();

    _loaded = true;
  }

  Surah surah(int id) => surahs.firstWhere((s) => s.id == id);

  List<String> ayahsOf(int surah) => quran[surah] ?? const [];

  QuranPage pageOf(int page) => pages[page - 1];

  /// آيات صفحة معيّنة مع أرقامها.
  List<({int surah, int ayah, String text})> versesOfPage(int page) {
    final p = pageOf(page);
    final out = <({int surah, int ayah, String text})>[];
    var s = p.fromSurah;
    var a = p.fromAyah;
    while (s < p.toSurah || (s == p.toSurah && a <= p.toAyah)) {
      final list = ayahsOf(s);
      if (a - 1 < list.length) {
        out.add((surah: s, ayah: a, text: list[a - 1]));
      }
      if (a >= list.length) {
        s += 1;
        a = 1;
      } else {
        a += 1;
      }
    }
    return out;
  }

  /// صفحة تبدأ عندها سورة معيّنة.
  int pageOfSurah(int surahId) => surah(surahId).pageStart;
}
