import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/ui/screens/more_screen.dart';
import 'package:maghfira/ui/theme.dart';

void main() {
  testWidgets('city picker shows a search field and offline cities',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: const Scaffold(body: Center(child: CityDialog())),
    ));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('اختر المدينة'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('الإسكندرية'), findsOneWidget);
  });
}
