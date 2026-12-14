import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/core/arabic.dart';
import 'package:maghfira/data/app_data.dart';
import 'package:maghfira/ui/screens/adhkar_screens.dart';
import 'package:maghfira/ui/theme.dart';

void main() {
  test('عدد التكرار من نص الذكر، وصفر لو مش مذكور', () {
    expect(dhikrRepeatCount('«سُبْحانَ رَبِّيَ العَظِيمِ» ثلاث مرَّاتٍ.'), 3);
    expect(dhikrRepeatCount('«سُبْحَانَ اللَّهِ وَبِحَمْدِهِ» مائة مرة.'), 100);
    expect(dhikrRepeatCount('«اللَّهُ أَكْبَرُ»'), 0);
  });

  // TODO: التيست ده لسه مش ناجح — عدّاد الأذكار مش هينزل قبل ما يعدّي.
  testWidgets('الذكر اللي ليه عدد بيختفي لما يخلص', (tester) async {
    await tester.runAsync(() => AppData.instance.load());
    final chapter = AppData.instance.adhkar
        .firstWhere((c) => c.items.any((it) => dhikrRepeatCount(it.text) > 1));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: AdhkarChapterScreen(chapterNumber: chapter.n),
    ));
    await tester.pump();
    expect(find.textContaining('ثلاث مر'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      if (find.textContaining('ثلاث مر').evaluate().isEmpty) break;
      final card = find.ancestor(
          of: find.textContaining('ثلاث مر').first, matching: find.byType(Card));
      await tester.tap(card.first, warnIfMissed: false);
      await tester.pump();
    }
    expect(find.textContaining('ثلاث مر'), findsNothing);
  });
}
