import 'package:flutter/material.dart';

import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';

class AdhkarListScreen extends StatefulWidget {
  const AdhkarListScreen({super.key, this.initialChapter});

  final int? initialChapter;

  @override
  State<AdhkarListScreen> createState() => _AdhkarListScreenState();
}

class _AdhkarListScreenState extends State<AdhkarListScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    final c = widget.initialChapter;
    if (c != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final chapter =
            AppData.instance.adhkar.firstWhere((x) => x.n == c);
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => AdhkarChapterScreen(chapterNumber: c)));
        if (mounted) setState(() => _query = chapter.title);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final list = AppData.instance.adhkar
        .where((c) => _query.isEmpty || c.title.contains(_query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              textAlign: TextAlign.right,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'ابحث في الأذكار',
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
          Expanded(
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final c = list[i];
                return ListTile(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          AdhkarChapterScreen(chapterNumber: c.n))),
                  leading: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: gold.withValues(alpha: 0.10),
                    ),
                    child: Text(arNum(c.n),
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 10,
                            color: gold)),
                  ),
                  title: Text(c.title,
                      style: TextStyle(
                          fontFamily: AppFonts.display, fontSize: 13.5)),
                  subtitle: Text('${arNum(c.items.length)} ذكر',
                      style: TextStyle(fontSize: 10.5, color: muted)),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'المصدر: ${AppData.instance.adhkarSource['book']} — '
              '${AppData.instance.adhkarSource['publisher']}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 9.5, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

class AdhkarChapterScreen extends StatefulWidget {
  const AdhkarChapterScreen({super.key, required this.chapterNumber});

  final int chapterNumber;

  @override
  State<AdhkarChapterScreen> createState() => _AdhkarChapterScreenState();
}

class _AdhkarChapterScreenState extends State<AdhkarChapterScreen> {
  late List<int> _left;
  late List<int> _orig;

  @override
  void initState() {
    super.initState();
    final c = AppData.instance.adhkar
        .firstWhere((x) => x.n == widget.chapterNumber);
    _orig = [for (final it in c.items) it.count ?? dhikrRepeatCount(it.text)];
    _left = List<int>.from(_orig);
  }

  void _tap(int i) {
    setState(() {
      _left[i] = _left[i] > 1 ? _left[i] - 1 : 0;
    });
  }

  void _resetAll() {
    final c = AppData.instance.adhkar
        .firstWhere((x) => x.n == widget.chapterNumber);
    setState(() {
      _orig = [for (final it in c.items) it.count ?? dhikrRepeatCount(it.text)];
      _left = List<int>.from(_orig);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final chapter =
        AppData.instance.adhkar.firstWhere((c) => c.n == widget.chapterNumber);
    // الأذكار اللي ليها عدد مذكور بس هي اللي بتتعدّ وتخلص.
    final counted = _orig.where((c) => c > 0).length;
    final done = [
      for (var i = 0; i < _orig.length; i++)
        if (_orig[i] > 0 && _left[i] == 0) i
    ].length;
    final allDone = counted > 0 && done == counted;

    return Scaffold(
      appBar: AppBar(
        title: Text(chapter.title),
        actions: [
          IconButton(
            tooltip: 'ابدأ من جديد',
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, right: 4),
            child: Text('خلصت ${arNum(done)} من ${arNum(counted)}',
                style: TextStyle(
                    fontFamily: AppFonts.display, fontSize: 11, color: muted)),
          ),
          if (allDone)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, color: gold, size: 34),
                    const SizedBox(height: 8),
                    Text('تمّت أذكار الباب بحمد الله',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 14,
                            color: gold)),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _resetAll,
                      child: const Text('أعد من جديد'),
                    ),
                  ],
                ),
              ),
            ),
          for (var i = 0; i < chapter.items.length; i++)
            if (_orig[i] == 0)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.items[i].text,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppFonts.quran,
                          fontSize: 19,
                          height: 2.0,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (chapter.items[i].notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'التخريج: حاشية ${chapter.items[i].notes.map(arNum).join('، ')}',
                          style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 9.5,
                              color: gold),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else if (_left[i] > 0)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _tap(i),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.items[i].text,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: AppFonts.quran,
                            fontSize: 19,
                            height: 2.0,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (chapter.items[i].notes.isNotEmpty)
                              Expanded(
                                child: Text(
                                  'التخريج: حاشية ${chapter.items[i].notes.map(arNum).join('، ')}',
                                  style: TextStyle(
                                      fontFamily: AppFonts.display,
                                      fontSize: 9.5,
                                      color: gold),
                                ),
                              )
                            else
                              const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _left[i] > 1
                                    ? 'باقي ${arNum(_left[i])}'
                                    : 'اضغط لما تخلص',
                                style: TextStyle(
                                    fontFamily: AppFonts.display,
                                    fontSize: 10.5,
                                    color: gold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          Text(
            'المصدر: ${AppData.instance.adhkarSource['book']}\n'
            '${AppData.instance.adhkarSource['publisher']}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: muted),
          ),
        ],
      ),
    );
  }
}
