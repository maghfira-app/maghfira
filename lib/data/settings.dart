import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/khatma_logic.dart';
import '../core/models.dart';

/// إعدادات المستخدم المحفوظة على الجهاز.
class Settings extends ChangeNotifier {
  Settings(this._prefs);

  final SharedPreferences _prefs;

  SharedPreferences get prefs => _prefs;

  static Future<Settings> load() async =>
      Settings(await SharedPreferences.getInstance());

  ThemeMode get themeMode {
    switch (_prefs.getString('themeMode') ?? 'system') {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString('themeMode', mode.name);
    notifyListeners();
  }

  /// بطاقة الإهداء بتظهر مرة واحدة بس في أول تشغيل.
  bool get dedicationSeen => _prefs.getBool('dedicationSeen') ?? false;
  Future<void> setDedicationSeen() async {
    await _prefs.setBool('dedicationSeen', true);
    notifyListeners();
  }

  double get fontScale => _prefs.getDouble('fontScale') ?? 1.0;
  Future<void> setFontScale(double v) async {
    await _prefs.setDouble('fontScale', v.clamp(0.8, 2.0));
    notifyListeners();
  }

  String get cityName => _prefs.getString('cityName') ?? '';

  /// لو المستخدم كتب المدينة بنفسه، ما نغيّرهاش تلقائيًا بعد كده.
  bool get cityManual => _prefs.getBool('cityManual') ?? false;

  /// هل عندنا إحداثيات حقيقية من الجهاز؟
  bool get hasDeviceFix => _prefs.getBool('hasDeviceFix') ?? false;

  /// هل الإحداثيات جاية من تحديد طازج، ولا من آخر تحديد معروف قديم؟
  bool get locationFresh => _prefs.getBool('locationFresh') ?? false;

  /// هل سألناه مرة على إذن التنبيهات، وإيه كانت إجابته؟
  bool get notifAsked => _prefs.getBool('notifAsked') ?? false;
  bool get notifGranted => _prefs.getBool('notifGranted') ?? false;
  String get country => _prefs.getString('country') ?? 'Egypt';
  /// الإحداثيات اللي بنحسب بيها. لو مفيش تحديد سليم، بنرجع للمرج (القاهرة)
  /// وبنقول للمستخدم في الإعدادات إن دي مش إحداثيات جهازه.
  static const defaultLat = 30.1530;
  static const defaultLon = 31.3590;
  static const defaultLabel = 'المرج، القاهرة';

  double get latitude {
    final v = _prefs.getDouble('lat');
    if (v == null || v == 0 || v.abs() > 90) return defaultLat;
    return v;
  }

  double get longitude {
    final v = _prefs.getDouble('lon');
    if (v == null || v == 0 || v.abs() > 180) return defaultLon;
    return v;
  }

  /// تحديد تلقائي من موقع الجهاز: الإحداثيات هي إحداثياته الحقيقية، والاسم مجرد لافتة.
  Future<void> setDetectedCity(String name, double lat, double lon,
      {bool fresh = true}) async {
    await _prefs.setString('cityName', name);
    await _prefs.setString('country', 'Egypt');
    await _prefs.setDouble('lat', lat);
    await _prefs.setDouble('lon', lon);
    await _prefs.setBool('hasDeviceFix', true);
    await _prefs.setBool('locationFresh', fresh);
    notifyListeners();
  }

  /// مفيش تحديد خالص: بنحسب على المرج وبنقول للمستخدم كده بصراحة.
  Future<void> setNoDeviceFix() async {
    await _prefs.setBool('hasDeviceFix', false);
    await _prefs.setBool('locationFresh', false);
    if (!cityManual) {
      await _prefs.setString('cityName', defaultLabel);
      await _prefs.remove('lat');
      await _prefs.remove('lon');
    }
    notifyListeners();
  }

  Future<void> setNotifAsked(bool granted) async {
    await _prefs.setBool('notifAsked', true);
    await _prefs.setBool('notifGranted', granted);
    notifyListeners();
  }

  /// اختيار يدوي: بيغلب التحديد التلقائي من بعد كده.
  Future<void> setCity(String name, String countryName, double lat, double lon) async {
    await _prefs.setBool('cityManual', true);
    await _prefs.setString('cityName', name);
    await _prefs.setString('country', countryName);
    await _prefs.setDouble('lat', lat);
    await _prefs.setDouble('lon', lon);
    notifyListeners();
  }

  int get reciterId => _prefs.getInt('reciterId') ?? 123;
  Future<void> setReciter(int id) async {
    await _prefs.setInt('reciterId', id);
    notifyListeners();
  }

  ReadPosition? get lastRead {
    final raw = _prefs.getString('lastRead');
    if (raw == null) return null;
    return ReadPosition.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setLastRead(int surah, int ayah) async {
    await _prefs.setString(
        'lastRead', jsonEncode(ReadPosition(surah, ayah).toJson()));
    notifyListeners();
  }

  /// موضع بداية الجلسة الحالية (أول آية فُتحت).
  ReadPosition? get sessionStart {
    final raw = _prefs.getString('sessionStart');
    if (raw == null) return null;
    return ReadPosition.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setSessionStart(int surah, int ayah) async {
    await _prefs.setString(
        'sessionStart', jsonEncode(ReadPosition(surah, ayah).toJson()));
    notifyListeners();
  }

  int get salawatCount => _prefs.getInt('salawatCount') ?? 0;
  Future<void> setSalawatCount(int v) async {
    await _prefs.setInt('salawatCount', v);
    notifyListeners();
  }

  int get tasbihCount => _prefs.getInt('tasbihCount') ?? 0;
  Future<void> setTasbihCount(int v) async {
    await _prefs.setInt('tasbihCount', v);
    notifyListeners();
  }

  KhatmaPlan? get khatma {
    final days = _prefs.getInt('khatmaDays');
    final start = _prefs.getString('khatmaStart');
    if (days == null || start == null) return null;
    return KhatmaPlan(
      totalDays: days,
      startDate: DateTime.parse(start),
      pagesRead: _prefs.getInt('khatmaPages') ?? 0,
    );
  }

  Future<void> startKhatma(int days) async {
    final now = DateTime.now();
    await _prefs.setInt('khatmaDays', days);
    await _prefs.setString(
        'khatmaStart', DateTime(now.year, now.month, now.day).toIso8601String());
    await _prefs.setInt('khatmaPages', 0);
    notifyListeners();
  }

  Future<void> setKhatmaPages(int pages) async {
    await _prefs.setInt('khatmaPages', pages.clamp(0, KhatmaPlan.totalPages));
    notifyListeners();
  }

  Future<void> cancelKhatma() async {
    await _prefs.remove('khatmaDays');
    await _prefs.remove('khatmaStart');
    await _prefs.remove('khatmaPages');
    notifyListeners();
  }

  String? get adhanFilePath => _prefs.getString('adhanFilePath');
  bool get adhanCustomSound => _prefs.getBool('adhanCustomSound') ?? false;

  Future<void> setAdhanFilePath(String? path) async {
    if (path == null) {
      await _prefs.remove('adhanFilePath');
      await _prefs.setBool('adhanCustomSound', false);
    } else {
      await _prefs.setString('adhanFilePath', path);
      await _prefs.setBool('adhanCustomSound', true);
    }
    notifyListeners();
  }

  bool get salawatOn => _prefs.getBool('salawatOn') ?? false;
  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Set<String> worshipDone(DateTime day) {
    final raw = _prefs.getString('worship_${_dayKey(day)}');
    if (raw == null || raw.isEmpty) return <String>{};
    return raw.split(',').toSet();
  }

  Future<void> toggleWorship(DateTime day, String key, bool on) async {
    final cur = worshipDone(day);
    if (on) {
      cur.add(key);
    } else {
      cur.remove(key);
    }
    await _prefs.setString('worship_${_dayKey(day)}', cur.join(','));
    notifyListeners();
  }

  bool get morningAdhkarOn => _prefs.getBool('morningAdhkarOn') ?? false;
  bool get eveningAdhkarOn => _prefs.getBool('eveningAdhkarOn') ?? false;
  bool get kahfOn => _prefs.getBool('kahfOn') ?? false;
  Future<void> setAdhkarReminder(String which, bool on) async {
    await _prefs.setBool(which, on);
    notifyListeners();
  }

  int get salawatMinutes => _prefs.getInt('salawatMinutes') ?? 60;
  Future<void> setSalawat(bool on, int minutes) async {
    await _prefs.setBool('salawatOn', on);
    await _prefs.setInt('salawatMinutes', minutes);
    notifyListeners();
  }

  bool get prayersOn => _prefs.getBool('prayersOn') ?? true;
  Future<void> setPrayers(bool on) async {
    await _prefs.setBool('prayersOn', on);
    notifyListeners();
  }

  String get adhanFile =>
      _prefs.getString('adhanFile') ?? 'adhan_faisal_numan';
  Future<void> setAdhanFile(String f) async {
    await _prefs.setString('adhanFile', f);
    notifyListeners();
  }

  bool get prePrayerOn => _prefs.getBool('prePrayerOn') ?? true;
  Future<void> setPrePrayer(bool on) async {
    await _prefs.setBool('prePrayerOn', on);
    notifyListeners();
  }

  int get inactivityDays => _prefs.getInt('inactivityDays') ?? 0;
  Future<void> setInactivityDays(int days) async {
    await _prefs.setInt('inactivityDays', days);
    notifyListeners();
  }

  // بقاء التطبيق شغال في الخلفية، والودجت العائم، وأسئلة الصلاحيات مرة واحدة.
  /// يقرأ القيم من التخزين تاني — بيفيد لما الكارت العائم يقفل نفسه من بره التطبيق.
  Future<void> reloadFromDisk() async {
    await _prefs.reload();
    notifyListeners();
  }

  bool get keepAliveOn => _prefs.getBool('keepAliveOn') ?? true;
  Future<void> setKeepAliveOn(bool v) async {
    await _prefs.setBool('keepAliveOn', v);
    notifyListeners();
  }

  bool get overlayOn => _prefs.getBool('overlayOn') ?? false;
  int get overlaySeconds => _prefs.getInt('overlaySeconds') ?? 120;
  Future<void> setOverlay(bool on, int seconds) async {
    await _prefs.setBool('overlayOn', on);
    await _prefs.setInt('overlaySeconds', seconds);
    notifyListeners();
  }

  bool get locationAsked => _prefs.getBool('locationAsked') ?? false;
  Future<void> setLocationAsked() async {
    await _prefs.setBool('locationAsked', true);
    notifyListeners();
  }

  bool get batteryAsked => _prefs.getBool('batteryAsked') ?? false;
  Future<void> setBatteryAsked() async {
    await _prefs.setBool('batteryAsked', true);
    notifyListeners();
  }
}
