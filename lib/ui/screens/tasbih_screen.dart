import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../../core/models.dart';
import '../../data/app_data.dart';
import '../theme.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const List<String> _favourites = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
  ];

  String _text = _favourites[0];
  String? _chapter;
  int? _target;

  Future<void> _pickDhikr() async {
    final picked = await Navigator.of(context).push<_PickedDhikr>(
      MaterialPageRoute(builder: (_) => const _DhikrPickerScreen()),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _text = picked.text;
      _chapter = picked.chapter;
      _target = picked.count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final count = settings.tasbihCount;

    return Column(
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _text,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontFamily: AppFonts.quran, fontSize: 22, color: gold),
          ),
        ),
        if (_chapter != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_chapter!,
                style: TextStyle(fontSize: 10, color: muted)),
          ),
        const SizedBox(height: 4),
        Text('اضغط في أي مكان للعدّ',
            style: TextStyle(fontSize: 11, color: muted)),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (_target != null && count >= _target!) {
                HapticFeedback.mediumImpact();
                return;
              }
              HapticFeedback.selectionClick();
              settings.setTasbihCount(count + 1);
            },
            onLongPress: () => settings.setTasbihCount(0),
            child: Center(
              child: Container(
                width: 220,
                height: 220,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: gold.withValues(alpha: 0.35)),
                  gradient: RadialGradient(colors: [
                    gold.withValues(alpha: 0.12),
                    Colors.transparent,
                  ]),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(arNum(count),
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 56,
                            fontWeight: FontWeight.w700,
                            color: gold)),
                    if (_target != null)
                      Text('من ${arNum(_target!)}',
                          style: TextStyle(fontSize: 11, color: muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: List.generate(_favourites.length, (i) {
            final selected = _text == _favourites[i];
            return ChoiceChip(
              label: Text(_favourites[i],
                  style: TextStyle(
                      fontFamily: AppFonts.quran,
                      fontSize: 12,
                      color: selected ? const Color(0xFF0B241C) : gold)),
              selected: selected,
              selectedColor: gold,
              backgroundColor: gold.withValues(alpha: 0.08),
              onSelected: (_) => setState(() {
                _text = _favourites[i];
                _chapter = null;
                _target = null;
              }),
            );
          }),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: _pickDhikr,
          icon: Icon(Icons.menu_book_outlined, size: 18, color: gold),
          label: Text('كل الأذكار',
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 12, color: gold)),
        ),
        TextButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            settings.setTasbihCount(0);
          },
          icon: Icon(Icons.restart_alt, size: 18, color: muted),
          label: Text('تصفير العدّاد',
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 12, color: muted)),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _PickedDhikr {
  final String text;
  final String chapter;
  final int? count;
  const _PickedDhikr(this.text, this.chapter, this.count);
}

/// قائمة كل الأذكار من حصن المسلم، مجمّعة بالأبواب ومع بحث.
class _DhikrPickerScreen extends StatefulWidget {
  const _DhikrPickerScreen();

  @override
  State<_DhikrPickerScreen> createState() => _DhikrPickerScreenState();
}

class _DhikrPickerScreenState extends State<_DhikrPickerScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final chapters = AppData.instance.adhkar;
    final needle = normalizeArabic(_q.trim());

    final rows = <Widget>[];
    for (final c in chapters) {
      final matches = needle.isEmpty
          ? c.items
          : c.items
              .where((it) => normalizeArabic(it.text).contains(needle))
              .toList();
      final chapterMatches = needle.isEmpty
          ? true
          : normalizeArabic(c.title).contains(needle);
      final shown = chapterMatches ? c.items : matches;
      if (shown.isEmpty) continue;
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Text(c.title,
            style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 12,
                color: gold)),
      ));
      for (final it in shown) {
        rows.add(InkWell(
          onTap: () => Navigator.of(context)
              .pop(_PickedDhikr(it.text, c.title, it.count)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    it.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: AppFonts.naskh,
                        fontSize: 15,
                        height: 1.8,
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
                if (it.count != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 6),
                    child: Text('× ${arNum(it.count!)}',
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 11,
                            color: gold)),
                  ),
              ],
            ),
          ),
        ));
        rows.add(Divider(
            height: 1, color: muted.withValues(alpha: 0.15), indent: 16));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('كل الأذكار')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: 'دوّر على ذكر',
                prefixIcon: Icon(Icons.search, size: 20, color: muted),
                isDense: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: Text('مفيش ذكر بالكلمة دي',
                        style: TextStyle(fontSize: 13, color: muted)))
                : ListView(children: rows),
          ),
        ],
      ),
    );
  }
}
