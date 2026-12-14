import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/core/arabic.dart';

void main() {
  const names = [
    'سُورَةُ الْكَهْفِ',
    'سُورَةُ إِبْرَاهِيمَ',
    'سُورَةُ سَبَإٍ',
    'سُورَةُ يس',
    'سُورَةُ النَّاسِ',
  ];
  bool hit(String q) => names.any((n) =>
      normalizeArabic(n).contains(normalizeArabic(q)));

  test('unvocalised queries match vocalised names', () {
    expect(hit('الكهف'), isTrue);
    expect(hit('ابراهيم'), isTrue);
    expect(hit('إبراهيم'), isTrue);
    expect(hit('سبا'), isTrue);
    expect(hit('يس'), isTrue);
    expect(hit('الناس'), isTrue);
    expect(hit('سورة الكهف'), isTrue);
    expect(hit('البقرة'), isFalse);
  });
}
