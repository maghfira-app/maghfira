import 'package:flutter/services.dart';

/// جسر مع أندرويد: الخدمة الأمامية، الموقع، والودجت العائم.
class SystemBridge {
  static const MethodChannel _ch = MethodChannel('maghfira/system');

  static Future<bool> startKeepAlive() async {
    try {
      return await _ch.invokeMethod<bool>('startKeepAlive') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stopKeepAlive() async {
    try {
      await _ch.invokeMethod('stopKeepAlive');
    } catch (_) {}
  }

  static Future<bool> hasLocationPermission() async {
    try {
      return await _ch.invokeMethod<bool>('hasLocationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestLocationPermission() async {
    try {
      return await _ch.invokeMethod<bool>('requestLocationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getLocation() async {
    try {
      return await _ch.invokeMapMethod<String, dynamic>('getLocation');
    } catch (_) {
      return null;
    }
  }

  /// تحديد واحد طازج من الجهاز. fresh=false معناها إن اللي رجع آخر تحديد معروف.
  static Future<Map<String, dynamic>?> getFreshLocation() async {
    try {
      return await _ch.invokeMapMethod<String, dynamic>('getFreshLocation');
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> reverseGeocode(double lat, double lon) async {
    try {
      return await _ch.invokeMapMethod<String, dynamic>(
          'reverseGeocode', {'lat': lat, 'lon': lon});
    } catch (_) {
      return null;
    }
  }

  static Future<bool> canDrawOverlays() async {
    try {
      return await _ch.invokeMethod<bool>('canDrawOverlays') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _ch.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  static Future<bool> startOverlay(List<String> items, int seconds) async {
    try {
      return await _ch.invokeMethod<bool>('startOverlay', {
        'items': items,
        'seconds': seconds,
      }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// رقم نسخة التطبيق اللي متثبتة على الجهاز (BuildConfig.VERSION_CODE).
  static Future<int> versionCode() async {
    try {
      return await _ch.invokeMethod<int>('versionCode') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// فتح لينك في المتصفح.
  static Future<bool> openUrl(String url) async {
    try {
      return await _ch.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// تشغيل عيّنة من صوت أذان مضمّن، أو إيقافها.
  static Future<bool> previewAdhan(String file) async {
    try {
      return await _ch.invokeMethod<bool>('previewAdhan', {'file': file}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stopPreview() async {
    try {
      await _ch.invokeMethod('stopPreview');
    } catch (_) {}
  }

  static Future<void> stopOverlay() async {
    try {
      await _ch.invokeMethod('stopOverlay');
    } catch (_) {}
  }
}
