import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// قسم الأحاديث — صحيح البخاري بترقيم الطبعة السلطانية (عبد الباقي).
class HadithEntry {
  HadithEntry({required this.number, required this.text});

  final String number;
  final String text;

  static HadithEntry fromJson(Map<String, dynamic> j) =>
      HadithEntry(number: j['n'] as String, text: j['t'] as String);
}

class HadithBookGroup {
  HadithBookGroup({required this.book, required this.hadiths});

  final String book;
  final List<HadithEntry> hadiths;

  static HadithBookGroup fromJson(Map<String, dynamic> j) => HadithBookGroup(
        book: j['book'] as String,
        hadiths: (j['hadiths'] as List)
            .map((h) => HadithEntry.fromJson(h as Map<String, dynamic>))
            .toList(),
      );
}

class HadithData {
  HadithData({
    required this.collection,
    required this.source,
    required this.note,
    required this.books,
  });

  final String collection;
  final String source;
  final String note;
  final List<HadithBookGroup> books;

  int get count => books.fold(0, (a, b) => a + b.hadiths.length);

  static Future<HadithData> load() async {
    final raw = await rootBundle.loadString('assets/data/hadith.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return HadithData(
      collection: (j['collection'] ?? '') as String,
      source: (j['source'] ?? '') as String,
      note: (j['note'] ?? '') as String,
      books: (j['books'] as List)
          .map((b) => HadithBookGroup.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }
}

const _fallback = <String>['AmiriQuran', 'NotoSansArabic'];

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  late final Future<HadithData> _future = HadithData.load();

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الأحاديث')),
      body: FutureBuilder<HadithData>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('تعذّر تحميل الأحاديث\n${snap.error}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: muted)),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(data.collection,
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontFamilyFallback: _fallback,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: gold)),
              const SizedBox(height: 4),
              Text('${data.count} حديثًا · ${data.books.length} كتب',
                  style: TextStyle(fontSize: 11, color: muted)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: gold.withValues(alpha: 0.25)),
                ),
                child: Text('${data.source}\n${data.note}',
                    style: TextStyle(fontSize: 10.5, height: 1.7, color: muted)),
              ),
              const SizedBox(height: 16),
              for (final b in data.books) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Text(b.book,
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontFamilyFallback: _fallback,
                          fontSize: 13,
                          color: gold)),
                ),
                for (final h in b.hadiths)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HadithDetailScreen(
                              collection: data.collection, entry: h),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _preview(h.text),
                              style: TextStyle(
                                  fontFamily: AppFonts.naskh,
                                  fontFamilyFallback: _fallback,
                                  fontSize: 15,
                                  height: 2.0,
                                  color:
                                      Theme.of(context).colorScheme.onSurface),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.bookmark_border, size: 13, color: gold),
                                const SizedBox(width: 5),
                                Text('حديث رقم ${h.number}',
                                    style: TextStyle(fontSize: 10.5, color: muted)),
                                const Spacer(),
                                Icon(Icons.chevron_left, size: 16, color: muted),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _preview(String text) {
    const limit = 240;
    if (text.length <= limit) return text;
    final cut = text.lastIndexOf(' ', limit);
    return '${text.substring(0, cut > 80 ? cut : limit).trimRight()}...';
  }
}

class HadithDetailScreen extends StatelessWidget {
  const HadithDetailScreen({
    super.key,
    required this.collection,
    required this.entry,
  });

  final String collection;
  final HadithEntry entry;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return Scaffold(
      appBar: AppBar(title: Text(collection)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                entry.text,
                style: TextStyle(
                    fontFamily: AppFonts.naskh,
                    fontFamilyFallback: _fallback,
                    fontSize: 17,
                    height: 2.1,
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.bookmark_border, size: 15, color: gold),
              const SizedBox(width: 6),
              Text('حديث رقم ${entry.number}',
                  style: TextStyle(fontSize: 11, color: muted)),
            ],
          ),
        ],
      ),
    );
  }
}
