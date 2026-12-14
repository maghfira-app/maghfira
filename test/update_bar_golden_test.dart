import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/services/update_checker.dart';
import 'package:maghfira/ui/theme.dart';
import 'package:maghfira/ui/widgets/update_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeChecker extends UpdateChecker {
  FakeChecker(super.prefs, {this.info, this.card = false});

  final UpdateInfo? info;
  final bool card;

  @override
  UpdateInfo? get pending => info;

  @override
  bool get asCard => card;
}

Future<void> _load(String family, String path) async {
  final f = File(path);
  if (!f.existsSync()) {
    // ignore: avoid_print
    print('missing font $path');
    return;
  }
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  await loader.load();
}

Widget _app(UpdateChecker checker, ThemeMode mode) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      locale: const Locale('ar'),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Text('محتوى الشاشة',
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontFamilyFallback: const ['NotoSansArabic'],
                          fontSize: 14)),
                ),
              ),
              UpdateBar(checker: checker),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'المصحف'),
            NavigationDestination(icon: Icon(Icons.auto_stories_outlined), label: 'الختمة'),
            NavigationDestination(icon: Icon(Icons.circle_outlined), label: 'السبحة'),
            NavigationDestination(icon: Icon(Icons.more_horiz), label: 'المزيد'),
          ],
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _load('NotoKufiArabic', 'assets/fonts/NotoKufiArabic-Regular.ttf');
    await _load('NotoSansArabic', 'assets/fonts/NotoSansArabic-Regular.ttf');
    await _load('MaterialIcons', 'build/flutter_assets/fonts/MaterialIcons-Regular.otf');
  });

  const info = UpdateInfo(versionCode: 2040, url: 'https://example.test/a.apk', versionName: '1.0.40');

  final cases = <String, Map<String, dynamic>>{
    'update_bar_dark': {'mode': ThemeMode.dark, 'card': false},
    'update_card_dark': {'mode': ThemeMode.dark, 'card': true},
    'update_bar_light': {'mode': ThemeMode.light, 'card': false},
  };

  cases.forEach((name, cfg) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final checker = FakeChecker(prefs, info: info, card: cfg['card'] as bool);

      await tester.pumpWidget(_app(checker, cfg['mode'] as ThemeMode));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  });
}
