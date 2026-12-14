import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';
import 'mushaf_pages_screen.dart';
import 'quran_reader_screen.dart';

class QuranListScreen extends StatefulWidget {
  const QuranListScreen({super.key});

  @override
  State<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends State<QuranListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    final s = AppScope.of(context).settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final last = s.lastRead;
    final list = data.surahs
        .where((x) =>
            _query.isEmpty ||
            normalizeArabic(x.name).contains(normalizeArabic(_query)))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 2),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MushafPagesScreen())),
              icon: const Icon(Icons.auto_stories_outlined, size: 18),
              label: const Text('المصحف بالصفحات',
                  style: TextStyle(fontFamily: AppFonts.display, fontSize: 13.5)),
              style: FilledButton.styleFrom(
                backgroundColor: gold.withValues(alpha: 0.14),
                foregroundColor: gold,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
          child: TextField(
            textAlign: TextAlign.right,
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة',
              hintStyle: TextStyle(fontFamily: AppFonts.ui, color: muted),
              prefixIcon: Icon(Icons.search, color: muted),
              filled: true,
              fillColor: Theme.of(context).cardTheme.color,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (last != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuranReaderScreen(
                      surahId: last.surah, initialAyah: last.ayah),
                )),
                leading: Icon(Icons.bookmark_outline, color: gold),
                title: Text('رجّعني لمكاني',
                    style: TextStyle(
                        fontFamily: AppFonts.display, fontSize: 13, color: gold)),
                subtitle: Text(
                  '${data.surah(last.surah).short} · آية ${arNum(last.ayah)}',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final surah = list[i];
              return ListTile(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => QuranReaderScreen(surahId: surah.id))),
                leading: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gold.withValues(alpha: 0.10),
                    border: Border.all(color: gold.withValues(alpha: 0.35)),
                  ),
                  child: Text(arNum(surah.id),
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 11,
                          color: gold)),
                ),
                title: Text(surah.name,
                    style: TextStyle(
                        fontFamily: AppFonts.display, fontSize: 15)),
                subtitle: Text(
                  '${surah.place} · ${arNum(surah.verses)} آية · صفحة ${arNum(surah.pageStart)}',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
