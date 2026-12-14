import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../app.dart';
import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';

/// المصحف كصفحات: ٦٠٤ صفحة بحدود مصحف المدينة وتقسيم السطور نفسه.
class MushafPagesScreen extends StatefulWidget {
  const MushafPagesScreen({super.key, this.startPage = 1});

  final int startPage;

  @override
  State<MushafPagesScreen> createState() => _MushafPagesScreenState();
}

class _MushafPagesScreenState extends State<MushafPagesScreen> {
  static const int _total = 604;

  late final PageController _pc;
  Map<String, List<String>> _pages = const {};
  Map<String, int> _juz = const {};
  int _page = 1;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _page = widget.startPage.clamp(1, _total);
    _pc = PageController(initialPage: _page - 1);
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/mushaf_pages.json');
    final d = jsonDecode(raw) as Map<String, dynamic>;
    final pages = (d['pages'] as Map).map(
        (k, v) => MapEntry(k as String, (v as List).cast<String>()));
    final juz = (d['juz'] as Map?)?.map(
            (k, v) => MapEntry(k as String, (v as num).toInt())) ??
        const <String, int>{};
    if (!mounted) return;
    setState(() {
      _pages = pages;
      _juz = juz;
      _ready = true;
    });
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  Future<void> _goTo(int page) async {
    final p = page.clamp(1, _total);
    await _pc.animateToPage(p - 1,
        duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
  }

  void _askPage() {
    final c = TextEditingController(text: arNum(_page));
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اذهب إلى صفحة',
            style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'من ١ إلى ٦٠٤'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              final v = int.tryParse(c.text.replaceAllMapped(
                  RegExp(r'[٠-٩]'),
                  (m) => '${m.group(0)!.codeUnitAt(0) - 0x0660}'));
              Navigator.pop(ctx);
              if (v != null) _goTo(v);
            },
            child: const Text('روح'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final juz = _juz['$_page'];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('المصحف'),
            Text(
              'صفحة ${arNum(_page)} من ${arNum(_total)}'
              '${juz != null ? ' · جزء ${arNum(juz)}' : ''}',
              style:
                  TextStyle(fontFamily: AppFonts.ui, fontSize: 10, color: muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'اسمع السورة من أول الصفحة',
            onPressed: () async {
              final scope = AppScope.of(context);
              final page = AppData.instance.pageOf(_page);
              final surahId = page.fromSurah;
              final reciter = AppData.instance.reciters.firstWhere(
                  (r) => r.id == scope.settings.reciterId,
                  orElse: () => AppData.instance.reciters.first);
              if (!reciter.has(surahId)) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('القارئ المختار مش عنده السورة دي')));
                return;
              }
              await scope.audio.toggle(reciter, surahId,
                  surahName: AppData.instance.surah(surahId).name);
            },
            icon: Icon(Icons.play_circle_outline, color: gold),
          ),
          IconButton(
            tooltip: 'اذهب إلى صفحة',
            onPressed: _askPage,
            icon: Icon(Icons.search, color: gold),
          ),
        ],
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : PageView.builder(
              controller: _pc,
              itemCount: _total,
              reverse: true,
              onPageChanged: (i) => setState(() => _page = i + 1),
              itemBuilder: (_, i) {
                final lines = _pages['${i + 1}'] ?? const <String>[];
                return _MushafPage(
                  page: i + 1,
                  lines: lines,
                  onTap: () => _goTo(_page + (i + 1 <= _page ? 1 : -1)),
                );
              },
            ),
    );
  }
}

class _MushafPage extends StatelessWidget {
  const _MushafPage(
      {required this.page, required this.lines, required this.onTap});

  final int page;
  final List<String> lines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: gold.withValues(alpha: 0.35)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              Expanded(
                child: lines.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          for (final line in lines)
                            Expanded(
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: Text(
                                    line,
                                    maxLines: 1,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: 'UthmanicHafs',
                                      fontFamilyFallback: const [
                                        'AmiriQuran',
                                        'NotoSansArabic'
                                      ],
                                      fontSize: 26,
                                      height: 1.9,
                                      color: onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 6),
              Text('${arNum(page)}',
                  style: TextStyle(
                      fontFamily: AppFonts.display, fontSize: 11, color: gold)),
            ],
          ),
        ),
      ),
    );
  }
}
