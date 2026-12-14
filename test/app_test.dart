import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/app.dart';
import 'package:maghfira/data/app_data.dart';
import 'package:maghfira/data/settings.dart';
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

  testWidgets('الرئيسية والتبويبات تفتح', (tester) async {
    final settings = await Settings.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(SakinaApp(settings: settings));
    await tester.pump(const Duration(milliseconds: 1700)); // شاشة البداية
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ورد القرآن النهاردة'), findsOneWidget);
    expect(find.textContaining('ذكر الوقت الحالي'), findsOneWidget);

    await tester.tap(find.text('المصحف'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('الْفَاتِحَةِ'), findsWidgets);

    await tester.tap(find.text('الختمة'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ختمة القرآن'), findsOneWidget);

    await tester.tap(find.text('السبحة'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('سُبْحَانَ اللَّهِ'), findsWidgets);

    await tester.tap(find.text('المزيد'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('المظهر'), findsOneWidget);
  });

  testWidgets('المصحف يعرض آيات الفاتحة كاملة', (tester) async {
    SharedPreferences.setMockInitialValues({'dedicationSeen': true});
    final settings = await Settings.load();
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(SakinaApp(settings: settings));
    await tester.pump(const Duration(milliseconds: 1700)); // شاشة البداية
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('المصحف'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('الْفَاتِحَةِ').first);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('الْفَاتِحَةِ'), findsWidgets);
    expect(find.byType(RichText), findsWidgets);
  });
}
