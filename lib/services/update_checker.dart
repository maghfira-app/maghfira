import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'system.dart';

/// تحديث متاح زي ما جاي من version.json.
class UpdateInfo {
  const UpdateInfo({
    required this.versionCode,
    required this.url,
    this.versionName,
  });

  final int versionCode;
  final String url;

  /// للعرض بس، مش للمقارنة أبدًا.
  final String? versionName;
}

/// بيقرأ version.json من الموقع وبيقول هل في نسخة أحدث من اللي على الجهاز.
///
/// أي حاجة غلط (مش ٢٠٠، أو انتهى الوقت، أو الرد مش JSON مفهوم) معناها
/// «مفيش تحديث» وبنعرضش حاجة.
class UpdateChecker extends ChangeNotifier {
  UpdateChecker(this._prefs);

  static const _endpoint = 'https://maghfira.pages.dev/version.json';
  static const _timeout = Duration(seconds: 5);
  static const _minGap = Duration(minutes: 15);
  static const _hideFor = Duration(hours: 15);

  static const _kHideUntil = 'updateHideUntil';
  static const _kHiddenCode = 'updateHiddenCode';

  final SharedPreferences _prefs;

  UpdateInfo? _pending;
  bool _asCard = false;
  DateTime? _lastCheck;
  bool _running = false;
  int? _ownCode;

  /// النسخة الأحدث اللي المفروض نعرضها، أو null لو مفيش.
  UpdateInfo? get pending => _pending;

  /// بعد «بعدين» وبعد ما الـ١٥ ساعة يعدّوا، بترجع كارت أكبر مش شريط.
  bool get asCard => _asCard;

  /// بيتنادى أول ما الشاشة تظهر وعند رجوع التطبيق للمقدمة.
  /// مش أكتر من فحص واحد كل ربع ساعة، وطلب واحد بس في المرة.
  Future<void> checkIfDue() async {
    if (_running) return;
    final now = DateTime.now();
    final last = _lastCheck;
    if (last != null && now.difference(last) < _minGap) return;
    _lastCheck = now;
    _running = true;
    try {
      final info = await _fetch();
      if (info == null) return; // مفيش تحديث، أو الفحص فشل: ما نغيّرش حاجة.
      final hiddenCode = _prefs.getInt(_kHiddenCode) ?? 0;
      final hideUntil = _prefs.getInt(_kHideUntil) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (info.versionCode == hiddenCode && nowMs < hideUntil) {
        if (_pending != null) {
          _pending = null;
          _asCard = false;
          notifyListeners();
        }
        return;
      }
      _pending = info;
      _asCard = info.versionCode == hiddenCode;
      notifyListeners();
    } finally {
      _running = false;
    }
  }

  /// «بعدين»: نخفيها ١٥ ساعة.
  Future<void> dismiss() async {
    final info = _pending;
    if (info == null) return;
    await _prefs.setInt(_kHiddenCode, info.versionCode);
    await _prefs.setInt(
      _kHideUntil,
      DateTime.now().add(_hideFor).millisecondsSinceEpoch,
    );
    _pending = null;
    _asCard = false;
    notifyListeners();
  }

  /// «نزّله»: بيفتح لينك التحميل في المتصفح وبس.
  Future<void> openDownloadPage() async {
    final info = _pending;
    if (info == null) return;
    await SystemBridge.openUrl(info.url);
  }

  Future<UpdateInfo?> _fetch() async {
    try {
      final res = await http
          .get(Uri.parse(_endpoint), headers: const {'Accept': 'application/json'})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      if (body is! Map) return null;

      final raw = body['versionCode'];
      int? code;
      if (raw is int) {
        code = raw;
      } else if (raw is num) {
        code = raw.toInt();
      } else if (raw is String) {
        code = int.tryParse(raw.trim());
      }
      if (code == null || code <= 0) return null;

      final own = await _ownVersionCode();
      if (own <= 0 || code <= own) return null;

      final url = body['url'];
      if (url is! String || !url.startsWith('https://')) return null;

      final name = body['versionName'];
      return UpdateInfo(
        versionCode: code,
        url: url,
        versionName: name is String && name.trim().isNotEmpty ? name.trim() : null,
      );
    } catch (_) {
      return null;
    }
  }

  Future<int> _ownVersionCode() async {
    final cached = _ownCode;
    if (cached != null) return cached;
    final v = await SystemBridge.versionCode();
    _ownCode = v;
    return v;
  }
}
