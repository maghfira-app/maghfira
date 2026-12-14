import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/app.dart';
import 'package:maghfira/data/settings.dart';

Future<void> _fonts() async {
  final f = {
    'NotoNaskhArabic': 'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'NotoKufiArabic': 'assets/fonts/NotoKufiArabic-Regular.ttf',
    'AmiriQuran': 'assets/fonts/AmiriQuran.ttf',
    'NotoSansArabic': 'assets/fonts/NotoSansArabic-Regular.ttf',
  };
  for (final e in f.entries) {
    final l = FontLoader(e.key)..addFont(rootBundle.load(e.value));
    await l.load();
  }
}

void main() {
  testWidgets('more screen render', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final settings = await Settings.load();
    await tester.runAsync(() async {
      await _fonts();
    });
    await tester.pumpWidget(SakinaApp(settings: settings));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('المزيد'));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/more_now.png'));
  });
}
