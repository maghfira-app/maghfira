class Surah {
  final int id;
  final String name;

  /// اسم قصير بدون «سُورَةُ» ولا تشكيل، للأماكن الضيقة.
  final String short;
  final String translit;
  final String place;
  final int verses;
  final int pageStart;
  final int pageEnd;
  final bool bismillahPre;

  const Surah({
    required this.id,
    required this.name,
    required this.short,
    required this.translit,
    required this.place,
    required this.verses,
    required this.pageStart,
    required this.pageEnd,
    required this.bismillahPre,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        id: j['id'] as int,
        name: j['name'] as String,
        short: (j['short'] as String?) ?? (j['name'] as String),
        translit: j['translit'] as String,
        place: j['place'] as String,
        verses: j['verses'] as int,
        pageStart: j['pageStart'] as int,
        pageEnd: j['pageEnd'] as int,
        bismillahPre: j['bismillahPre'] as bool,
      );
}

class Juz {
  final int n;
  final int fromSurah;
  final int fromAyah;
  final int toSurah;
  final int toAyah;
  final int verses;

  const Juz({
    required this.n,
    required this.fromSurah,
    required this.fromAyah,
    required this.toSurah,
    required this.toAyah,
    required this.verses,
  });

  factory Juz.fromJson(Map<String, dynamic> j) => Juz(
        n: j['n'] as int,
        fromSurah: (j['from'] as List)[0] as int,
        fromAyah: (j['from'] as List)[1] as int,
        toSurah: (j['to'] as List)[0] as int,
        toAyah: (j['to'] as List)[1] as int,
        verses: j['verses'] as int,
      );
}

class QuranPage {
  final int p;
  final int fromSurah;
  final int fromAyah;
  final int toSurah;
  final int toAyah;
  final int count;

  const QuranPage({
    required this.p,
    required this.fromSurah,
    required this.fromAyah,
    required this.toSurah,
    required this.toAyah,
    required this.count,
  });

  factory QuranPage.fromJson(Map<String, dynamic> j) => QuranPage(
        p: j['p'] as int,
        fromSurah: (j['from'] as List)[0] as int,
        fromAyah: (j['from'] as List)[1] as int,
        toSurah: (j['to'] as List)[0] as int,
        toAyah: (j['to'] as List)[1] as int,
        count: j['n'] as int,
      );
}

class PrayerEntry {
  final String name;
  final DateTime at;
  const PrayerEntry(this.name, this.at);
}

class PrayerTimes {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final int hijriDay;
  final int hijriMonth;
  final int hijriYear;

  const PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
  });

  List<PrayerEntry> get prayers => [
        PrayerEntry('الفجر', fajr),
        PrayerEntry('الظهر', dhuhr),
        PrayerEntry('العصر', asr),
        PrayerEntry('المغرب', maghrib),
        PrayerEntry('العشاء', isha),
      ];
}

class ReadPosition {
  final int surah;
  final int ayah;
  const ReadPosition(this.surah, this.ayah);

  Map<String, dynamic> toJson() => {'s': surah, 'a': ayah};
  factory ReadPosition.fromJson(Map<String, dynamic> j) =>
      ReadPosition(j['s'] as int, j['a'] as int);
  String get key => '$surah:$ayah';
}

class DhikrItem {
  final String text;
  final List<int> notes;

  /// عدد التكرار كما ورد في المصدر الموثّق، أو null لو المصدر ما ذكرش عددًا.
  final int? count;
  const DhikrItem(this.text, this.notes, [this.count]);

  factory DhikrItem.fromJson(Map<String, dynamic> j) => DhikrItem(
        j['text'] as String,
        (j['notes'] as List).cast<int>(),
        (j['count'] as num?)?.toInt(),
      );
}

class DhikrChapter {
  final int n;
  final String title;
  final List<DhikrItem> items;
  const DhikrChapter(this.n, this.title, this.items);

  factory DhikrChapter.fromJson(Map<String, dynamic> j) => DhikrChapter(
        j['n'] as int,
        j['title'] as String,
        (j['items'] as List)
            .map((e) => DhikrItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Reciter {
  final int id;
  final String name;
  final String style;
  final String server;

  /// أرقام السور المتاحة عند القارئ. فاضية = كل السور.
  final List<int> surahs;
  const Reciter(this.id, this.name, this.style, this.server,
      [this.surahs = const []]);

  bool has(int surah) => surahs.isEmpty || surahs.contains(surah);

  factory Reciter.fromJson(Map<String, dynamic> j) => Reciter(
        j['id'] as int,
        j['name'] as String,
        j['style'] as String,
        j['server'] as String,
        ((j['surahs'] as List<dynamic>?) ?? const [])
            .map((e) => e as int)
            .toList(),
      );

  /// رابط السورة على خادم القارئ (٣ أرقام).
  String surahUrl(int surah) =>
      '$server${surah.toString().padLeft(3, '0')}.mp3';
}


/// تسجيل أذان: صوت + سنده وترخيصه.
class AdhanOption {
  final String id;
  final String name;
  final String licence;
  final String author;
  final String file;
  final String page;
  const AdhanOption(this.id, this.name, this.licence, this.author,
      this.file, this.page);

  factory AdhanOption.fromJson(Map<String, dynamic> j) => AdhanOption(
        j['id'] as String,
        j['name'] as String,
        j['licence'] as String,
        j['author'] as String,
        j['file'] as String,
        j['page'] as String,
      );
}
