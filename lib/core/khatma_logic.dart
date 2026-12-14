import 'dart:math' as math;

/// يوم واحد من خطة الختمة.
class KhatmaDay {
  final int day;
  final int fromPage;
  final int toPage;
  const KhatmaDay(this.day, this.fromPage, this.toPage);

  int get pages => toPage - fromPage + 1;
}

class KhatmaPlan {
  static const int totalPages = 604;

  final int totalDays;
  final DateTime startDate;
  final int pagesRead;

  const KhatmaPlan({
    required this.totalDays,
    required this.startDate,
    required this.pagesRead,
  });

  double get pagesPerDay => totalPages / totalDays;

  bool get isValid => totalDays > 0 && totalDays <= totalPages;

  /// صفحات اليوم رقم [day] (يبدأ من ١)، مع توزيع الباقي على الأيام الأولى.
  KhatmaDay dayPlan(int day) {
    final int base = totalPages ~/ totalDays;
    final int extra = totalPages % totalDays;
    final int skip = day - 1 < extra ? day - 1 : extra;
    final int first = (day - 1) * base + skip + 1;
    final int count = base + (day <= extra ? 1 : 0);
    final int last = math.min<int>(first + count - 1, totalPages);
    return KhatmaDay(day, first, last);
  }

  /// رقم اليوم الحالي بالنسبة لتاريخ البداية (١..totalDays).
  int currentDay(DateTime now) {
    final d = DateTime(now.year, now.month, now.day)
        .difference(DateTime(startDate.year, startDate.month, startDate.day))
        .inDays;
    return (d + 1).clamp(1, totalDays);
  }

  bool isFinished(DateTime now) =>
      DateTime(now.year, now.month, now.day)
          .difference(DateTime(startDate.year, startDate.month, startDate.day))
          .inDays >= totalDays;

  double get progress => (pagesRead / totalPages).clamp(0.0, 1.0);

  int get daysDone => (pagesRead / pagesPerDay).floor().clamp(0, totalDays);

  int get daysLeft => (totalDays - daysDone).clamp(0, totalDays);
}
