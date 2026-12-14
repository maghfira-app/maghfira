import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/ui/screens/dedication_screen.dart';
import 'package:maghfira/ui/theme.dart';

Future<void> _loadFonts() async {
  final fonts = {
    'NotoNaskhArabic': ['assets/fonts/NotoNaskhArabic-Regular.ttf'],
    'NotoKufiArabic': ['assets/fonts/NotoKufiArabic-Regular.ttf'],
    'AmiriQuran': ['assets/fonts/AmiriQuran.ttf'],
    'NotoSansArabic': ['assets/fonts/NotoSansArabic-Regular.ttf'],
  };
  for (final e in fonts.entries) {
    final loader = FontLoader(e.key);
    for (final p in e.value) {
      loader.addFont(rootBundle.load(p));
    }
    await loader.load();
  }
}

void main() {
  testWidgets('dedication screen render', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await _loadFonts();
    });
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: DedicationScreen(onContinue: () {}),
    ));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(DedicationScreen),
        matchesGoldenFile('goldens/dedication.png'));
  });
}
