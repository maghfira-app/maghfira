import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// هيكل تجريبي لقسم قصص الأنبياء.
/// الآيات من نص تنزيل المتحقق. مفيش أي سرد مكتوب من عندنا.
class StoryVerse {
  StoryVerse({required this.surah, required this.ayah, required this.text});

  final int surah;
  final int ayah;
  final String text;

  static StoryVerse fromJson(Map<String, dynamic> j) => StoryVerse(
        surah: j['surah'] as int,
        ayah: j['ayah'] as int,
        text: j['text'] as String,
      );
}

class ProphetStory {
  ProphetStory({
    required this.id,
    required this.prophet,
    required this.title,
    required this.verses,
    required this.verseSource,
  });

  final String id;
  final String prophet;
  final String title;
  final List<StoryVerse> verses;
  final String verseSource;

  static ProphetStory fromJson(Map<String, dynamic> j) => ProphetStory(
        id: j['id'] as String,
        prophet: j['prophet'] as String,
        title: j['title'] as String,
        verseSource: (j['verseSource'] ?? '') as String,
        verses: (j['verses'] as List)
            .map((v) => StoryVerse.fromJson(v as Map<String, dynamic>))
            .toList(),
      );
}

const _fallback = <String>['AmiriQuran', 'NotoSansArabic'];

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late final Future<List<ProphetStory>> _future = _load();

  Future<List<ProphetStory>> _load() async {
    final raw = await rootBundle.loadString('assets/data/stories_fixture.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (j['stories'] as List)
        .map((s) => ProphetStory.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('قصص الأنبياء')),
      body: FutureBuilder<List<ProphetStory>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final stories = snap.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: gold.withValues(alpha: 0.35)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.science_outlined, size: 18, color: gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'هيكل تجريبي. كل قصة بآياتها من نص تنزيل المتحقق، '
                        'والأحاديث هتتضاف بعد التحقق من طبعتها. مفيش سرد مكتوب من عندنا.',
                        style: TextStyle(fontSize: 11, height: 1.6, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final s in stories)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => StoryScreen(story: s))),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.menu_book_outlined, color: gold, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.prophet,
                                    style: TextStyle(
                                        fontFamily: AppFonts.display,
                                        fontFamilyFallback: _fallback,
                                        fontSize: 14,
                                        color: gold)),
                                const SizedBox(height: 4),
                                Text('${s.title}، ${s.verses.length} آيات',
                                    style: TextStyle(
                                        fontSize: 11, color: muted)),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_left, color: muted),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key, required this.story});

  final ProphetStory story;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: Text(story.prophet)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Text(story.title,
              style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontFamilyFallback: _fallback,
                  fontSize: 15,
                  color: gold)),
          const SizedBox(height: 14),
          for (final v in story.verses)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '﴿${v.text}﴾',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                        fontFamily: AppFonts.quran,
                        fontFamilyFallback: _fallback,
                        fontSize: 21,
                        height: 2.2,
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text('سورة ${v.surah}، الآية ${v.ayah}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10.5, color: muted)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: gold.withValues(alpha: 0.25)),
            ),
            child: Text(
              'الأحاديث المرتبطة بالقصة: لسه بتتحقق على طبعتها ومش معروضة هنا.',
              style: TextStyle(fontSize: 11, height: 1.7, color: muted),
            ),
          ),
          const SizedBox(height: 12),
          Text(story.verseSource,
              style: TextStyle(fontSize: 10, color: muted)),
        ],
      ),
    );
  }
}
