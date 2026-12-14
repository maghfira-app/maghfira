import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';

/// كارت اليوم: آية أو حديث أو دعاء، بيتغيّر كل يوم، وممكن يتشارك كصورة.
class DailyCard extends StatefulWidget {
  const DailyCard({super.key});

  @override
  State<DailyCard> createState() => _DailyCardState();
}

class _DailyCardState extends State<DailyCard> {
  final GlobalKey _boundary = GlobalKey();
  bool _sharing = false;
  List<({int number, String text})> _hadiths = const [];

  @override
  void initState() {
    super.initState();
    _loadHadiths();
  }

  Future<void> _loadHadiths() async {
    try {
      final raw = await rootBundle.loadString('assets/data/hadith.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final out = <({int number, String text})>[];
      for (final b in (data['books'] as List)) {
        for (final h in ((b as Map)['hadiths'] as List)) {
          final m = h as Map;
          final n = m['number'];
          final t = m['text'];
          if (n is int && t is String && t.isNotEmpty) {
            out.add((number: n, text: t));
          }
        }
      }
      if (mounted) setState(() => _hadiths = out);
    } catch (_) {
      // من غير الأحاديث، الكارت هيفضل يعرض آية.
    }
  }

  // آيات مختارة معروفة، والنص نفسه بيتقرأ من ملف المصحف.
  static const List<(int, int)> _ayahs = [
    (2, 286),
    (2, 152),
    (3, 139),
    (13, 28),
    (39, 53),
    (94, 5),
    (65, 3),
    (2, 186),
    (40, 60),
    (17, 82),
    (8, 46),
    (3, 200),
  ];

  ({String kind, String text, String source}) _today() {
    final now = DateTime.now();
    final dayIndex = now.difference(DateTime(now.year, 1, 1)).inDays;

    // الجمعة دعاء، والأيام بالتناوب آية/حديث.
    if (now.weekday == DateTime.friday) {
      final chapters = AppData.instance.adhkar;
      final items = chapters
          .expand((c) => c.items)
          .where((it) => it.text.length > 60 && it.text.length < 320)
          .toList();
      final item = items[dayIndex % items.length];
      return (
        kind: 'دعاء اليوم',
        text: item.text,
        source: 'حصن المسلم',
      );
    }

    if (dayIndex.isEven) {
      final (surah, ayah) = _ayahs[dayIndex % _ayahs.length];
      final verses = AppData.instance.quran[surah] ?? const <String>[];
      final text = ayah <= verses.length ? verses[ayah - 1] : '';
      return (
        kind: 'آية اليوم',
        text: text,
        source: 'سورة ${AppData.instance.surah(surah).short} — آية ${arNum(ayah)}',
      );
    }

    final hadiths = _hadiths;
    if (hadiths.isEmpty) {
      final (surah, ayah) = _ayahs[dayIndex % _ayahs.length];
      final verses = AppData.instance.quran[surah] ?? const <String>[];
      return (
        kind: 'آية اليوم',
        text: ayah <= verses.length ? verses[ayah - 1] : '',
        source: 'سورة ${AppData.instance.surah(surah).short} — آية ${arNum(ayah)}',
      );
    }
    final h = hadiths[dayIndex % hadiths.length];
    return (
      kind: 'حديث اليوم',
      text: h.text,
      source: 'صحيح البخاري — حديث ${arNum(h.number)}',
    );
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final ctx = _boundary.currentContext;
      if (ctx == null) return;
      final boundary = ctx.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/maghfira-daily.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: 'مغفرة',
      ));
    } catch (_) {
      // لو المشاركة مش متاحة، منعملش حاجة.
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final item = _today();
    final isQuran = item.kind.startsWith('آية');

    return RepaintBoundary(
      key: _boundary,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold.withValues(alpha: 0.28)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(item.kind,
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 11,
                        color: gold)),
                const Spacer(),
                if (_sharing)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: gold),
                  )
                else
                  InkWell(
                    onTap: _share,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.ios_share, size: 16, color: muted),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.text,
              textDirection: TextDirection.rtl,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: isQuran ? AppFonts.quran : AppFonts.naskh,
                fontFamilyFallback: const ['AmiriQuran', 'NotoSansArabic'],
                fontSize: isQuran ? 17 : 14.5,
                height: isQuran ? 2.0 : 1.85,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(item.source,
                style: TextStyle(
                    fontFamily: AppFonts.display, fontSize: 9.5, color: muted)),
            const SizedBox(height: 4),
            Text('مغفرة',
                style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 8.5,
                    color: gold.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}
