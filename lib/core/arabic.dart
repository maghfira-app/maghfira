/// أدوات النصوص العربية والأرقام الهندية.
const List<String> _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// يحوّل الأرقام اللاتينية في [value] إلى أرقام هندية عربية.
String arNum(Object? value) {
  final s = value?.toString() ?? '';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    b.write(d == null ? ch : _arDigits[d]);
  }
  return b.toString();
}

/// ساعة بصيغة عربية، مثال: ٥:١٦
String arClock(int hour, int minute) {
  final isPm = hour >= 12;
  var h = hour % 12;
  if (h == 0) h = 12;
  final m = minute.toString().padLeft(2, '0');
  return '${arNum(h)}:${arNum(m)} ${isPm ? 'م' : 'ص'}';
}

String hoursPhrase(int n) {
  if (n == 1) return 'ساعة';
  if (n == 2) return 'ساعتين';
  if (n >= 3 && n <= 10) return '${arNum(n)} ساعات';
  return '${arNum(n)} ساعة';
}

String minutesPhrase(int n) {
  if (n == 1) return 'دقيقة';
  if (n == 2) return 'دقيقتين';
  if (n >= 3 && n <= 10) return '${arNum(n)} دقائق';
  return '${arNum(n)} دقيقة';
}

String daysPhrase(int n) {
  if (n == 1) return 'يوم';
  if (n == 2) return 'يومين';
  if (n >= 3 && n <= 10) return '${arNum(n)} أيام';
  return '${arNum(n)} يوم';
}

/// نص المدة المتبقية، مثال: باقي ٣ ساعات و٥٧ دقيقة
String remainingPhrase(Duration d) {
  final total = d.inSeconds;
  if (total <= 0) return 'حان الآن';
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  if (h == 0) return 'باقي ${minutesPhrase(m == 0 ? 1 : m)}';
  if (m == 0) return 'باقي ${hoursPhrase(h)}';
  return 'باقي ${hoursPhrase(h)} و${minutesPhrase(m)}';
}

/// أسماء الأشهر الهجرية كما ترد في التقويم.
const List<String> hijriMonths = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
  'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

String hijriLabel(int day, int month, int year) =>
    '${arNum(day)} ${hijriMonths[(month - 1).clamp(0, 11)]} ${arNum(year)}هـ';

/// تحويل ميلادي إلى هجري بالتقويم الحسابي (جدولي)، يُستخدم فقط لو
/// التاريخ الهجري الراجع من الخدمة ناقص أو صفر.
(int, int, int) tabularHijri(DateTime g) {
  var y = g.year;
  var m = g.month;
  final d = g.day;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100).floor();
  final b = 2 - a + (a / 4).floor();
  final jd = (365.25 * (y + 4716)).floor() +
      (30.6001 * (m + 1)).floor() +
      d +
      b -
      1524;
  var l = jd - 1948440 + 10632;
  final n = ((l - 1) ~/ 10631);
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final hm = (24 * l) ~/ 709;
  final hd = l - (709 * hm) ~/ 24;
  final hy = 30 * n + j - 30;
  return (hd, hm, hy);
}


/// تطبيع عربي للبحث: شيل التشكيل، وحّد الألف والهمزة والتاء المربوطة،
/// وشيل بادئة «سورة».
String normalizeArabic(String input) {
  var t = input;
  t = t.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u06D6-\u06ED]'), '');
  t = t.replaceAll(RegExp(r'[\u0622\u0623\u0625\u0671]'), '\u0627');
  t = t.replaceAll('\u0649', '\u064A');
  t = t.replaceAll('\u0629', '\u0647');
  t = t.replaceAll('\u0624', '\u0648');
  t = t.replaceAll('\u0626', '\u064A');
  t = t.replaceAll('\u0640', '');
  t = t.replaceAll('سورة', '');
  t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return t;
}


/// عدد التكرار المذكور في نص الذكر نفسه (في آخر النص)، أو صفر لو مش مذكور.
/// مش بنخترع أعدادًا: النص اللي مفيهوش عدد بيتعرض بدون عدّاد.
int dhikrRepeatCount(String text) {
  final t = text
      .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u06D6-\u06ED]'), '')
      .replaceAll('\u0640', '')
      .trim();
  final tail = t.length > 40 ? t.substring(t.length - 40) : t;
  const words = {
    'مرة': 1, 'مرتين': 2, 'ثلاث': 3, 'أربع': 4, 'خمس': 5, 'ست': 6,
    'سبع': 7, 'ثمان': 8, 'تسع': 9, 'عشر': 10, 'مائة': 100, 'مئة': 100,
  };
  for (final e in words.entries) {
    if (e.key == 'مرة') continue;
    if (tail.contains('${e.key} مرات') || tail.contains('${e.key} مرة')) {
      return e.value;
    }
  }
  if (tail.contains('مرتين')) return 2;
  if (tail.contains('مرة واحدة')) return 1;
  // مفيش عدد مذكور في النص: صفر يعني «مفيش عدّاد» مش «مرة واحدة».
  return 0;
}
