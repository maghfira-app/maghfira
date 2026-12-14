import 'package:flutter_test/flutter_test.dart';
import 'package:maghfira/ui/screens/hadith_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('hadith.json loads and parses', () async {
    final d = await HadithData.load();
    expect(d.books.isNotEmpty, true);
    expect(d.count, greaterThan(100));
    expect(d.source.isNotEmpty, true);
    print('COUNT=${d.count} BOOKS=${d.books.length} FIRST=${d.books.first.hadiths.first.text.substring(0, 40)}');
  });
}
