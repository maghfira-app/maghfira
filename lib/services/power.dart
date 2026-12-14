import 'package:flutter/services.dart';

/// استثناء التطبيق من تحسين البطارية، عشان التنبيهات الدقيقة توصل في وقتها.
class Power {
  static const MethodChannel _ch = MethodChannel('maghfira/power');

  static Future<bool> isIgnoringBattery() async {
    try {
      final r = await _ch.invokeMethod<bool>('isIgnoringBattery');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestIgnoreBattery() async {
    try {
      await _ch.invokeMethod('requestIgnoreBattery');
    } catch (_) {}
  }

  static Future<void> openBatterySettings() async {
    try {
      await _ch.invokeMethod('openBatterySettings');
    } catch (_) {}
  }
}
