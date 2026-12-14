import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/app.dart';
import 'package:maghfira/data/app_data.dart';
import 'package:maghfira/data/settings.dart';
import 'package:maghfira/services/audio_service.dart';
import 'package:maghfira/services/prayer_service.dart';
import 'package:maghfira/ui/theme.dart';
import 'package:maghfira/ui/widgets/dedication_card.dart';
import 'package:maghfira/ui/screens/adhkar_screens.dart';
import 'package:maghfira/ui/screens/hadith_screen.dart';
import 'package:maghfira/ui/screens/stories_screen.dart';
import 'package:maghfira/ui/screens/quran_reader_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'font_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadAppFonts();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppData.instance.load();
  });

  Future<Settings> shoot(WidgetTester tester, String name,
      {ThemeMode mode = ThemeMode.dark, Widget? page, String? tab}) async {
    final settings = await Settings.load();
    await settings.setThemeMode(mode);
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(SakinaApp(settings: settings));
    // عدّي شاشة البداية
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 400));
    if (tab != null) {
      await tester.tap(find.text(tab));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (page != null) {
      await tester.pumpWidget(AppScope(
        settings: settings,
        prayerService: PrayerService(settings.prefs),
        audio: AudioService(),
        child: MaterialApp(
          theme: mode == ThemeMode.dark ? AppTheme.dark() : AppTheme.light(),
          locale: const Locale('ar'),
          home: Directionality(textDirection: TextDirection.rtl, child: page),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
    return settings;
  }

  testWidgets('splash', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppData.instance.load();
    final settings = await Settings.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(SakinaApp(settings: settings));
    // صور الاختبار مابتتحمّلش لوحدها، فبنحمّل البوستر قبل اللقطة
    await tester.runAsync(() async {
      await precacheImage(const AssetImage('assets/images/poster.jpg'),
          tester.element(find.byType(MaterialApp)));
    });
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/splash.png'));
    await tester.pump(const Duration(milliseconds: 1600));
  });

  // شاشة الرئيسية بتعرض مواقيت محسوبة للحظة التشغيل، فمش قابلة لجولدن ثابت.



  testWidgets('quran reader', (t) => shoot(t, 'quran_reader',
      page: const QuranReaderScreen(surahId: 1)));

  testWidgets('khatma', (t) => shoot(t, 'khatma', tab: 'الختمة'));

  testWidgets('adhkar list', (t) => shoot(t, 'adhkar',
      page: const AdhkarListScreen()));

  testWidgets('more', (t) => shoot(t, 'more', tab: 'المزيد'));

  testWidgets('stories fixture', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppData.instance.load();
    final settings = await Settings.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      settings: settings,
      prayerService: PrayerService(settings.prefs),
      audio: AudioService(),
      child: MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('ar'),
        home: const Directionality(
            textDirection: TextDirection.rtl, child: StoriesScreen()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/stories_list.png'));
    // صفحة قصة
    await tester.tap(find.text('يوسف عليه السلام'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/stories_yusuf.png'));
  });

  testWidgets('hadith fixture', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppData.instance.load();
    final settings = await Settings.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      settings: settings,
      prayerService: PrayerService(settings.prefs),
      audio: AudioService(),
      child: MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('ar'),
        home: const Directionality(
            textDirection: TextDirection.rtl, child: HadithScreen()),
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/hadith_fixture.png'));
    // نفس الشاشة بالوضع النهاري
    await tester.pumpWidget(AppScope(
      settings: settings,
      prayerService: PrayerService(settings.prefs),
      audio: AudioService(),
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        home: const Directionality(
            textDirection: TextDirection.rtl, child: HadithScreen()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/hadith_fixture_light.png'));
  });

  testWidgets('dedication dark', (t) => shoot(t, 'dedication_dark',
      page: Scaffold(
        body: Center(child: DedicationCard(onClose: () {})),
      )));

  testWidgets('dedication light', (t) => shoot(t, 'dedication_light',
      mode: ThemeMode.light,
      page: Scaffold(
        body: Center(child: DedicationCard(onClose: () {})),
      )));
}
