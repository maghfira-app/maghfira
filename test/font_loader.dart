import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// يحمّل خطوط التطبيق الحقيقية في الاختبارات، عشان القياسات تبقى زي الموبايل
/// بدل خط الاختبار المربعات.
Future<void> loadAppFonts() async {
  const families = <String, List<String>>{
    'NotoSansArabic': [
      'assets/fonts/NotoSansArabic-Regular.ttf',
      'assets/fonts/NotoSansArabic-Bold.ttf',
    ],
    'NotoKufiArabic': [
      'assets/fonts/NotoKufiArabic-Regular.ttf',
      'assets/fonts/NotoKufiArabic-Bold.ttf',
    ],
    'NotoNaskhArabic': [
      'assets/fonts/NotoNaskhArabic-Regular.ttf',
      'assets/fonts/NotoNaskhArabic-Bold.ttf',
    ],
    'AmiriQuran': ['assets/fonts/AmiriQuran.ttf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }

  // أيقونات Material — تُحمَّل من ملف عشان اللقطات تبان زي الموبايل.
  const iconPath =
      '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(iconPath).existsSync()) {
    final bytes = await File(iconPath).readAsBytes();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
}
