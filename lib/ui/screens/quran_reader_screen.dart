import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';
import '../widgets/reciter_picker.dart';

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key, required this.surahId, this.initialAyah});

  final int surahId;
  final int? initialAyah;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final ItemScrollController _scroll = ItemScrollController();
  final ItemPositionsListener _positions = ItemPositionsListener.create();
  late final List<String> _ayahs;
  int _current = 1;
  bool _marked = false;

  @override
  void initState() {
    super.initState();
    _ayahs = AppData.instance.ayahsOf(widget.surahId);
    _current = widget.initialAyah ?? 1;
    _positions.itemPositions.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final s = AppScope.of(context).settings;
      await s.setSessionStart(widget.surahId, _current);
      if (_current > 1) {
        _scroll.jumpTo(index: _current - 1, alignment: 0.15);
      }
    });
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final positions = _positions.itemPositions.value;
    if (positions.isEmpty) return;
    final first = positions.reduce((a, b) => a.index <= b.index ? a : b);
    final ayah = first.index + 1;
    if (ayah != _current) {
      setState(() => _current = ayah);
      AppScope.of(context).settings.setLastRead(widget.surahId, ayah);
    }
  }

  Future<void> _changeReciter(BuildContext context) async {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final id = await showReciterPicker(context);
    if (id == null || id == s.reciterId) return;
    await scope.audio.stop();
    await s.setReciter(id);
    if (!mounted) return;
    final reciter = AppData.instance.reciters.firstWhere((r) => r.id == id,
        orElse: () => AppData.instance.reciters.first);
    if (!reciter.has(widget.surahId)) return;
    await scope.audio.toggle(reciter, widget.surahId);
  }

  Future<void> _play() async {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final reciter = AppData.instance.reciters.firstWhere(
        (r) => r.id == s.reciterId,
        orElse: () => AppData.instance.reciters.first);
    await scope.audio.toggle(reciter, widget.surahId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final settings = scope.settings;
    final activeReciter = AppData.instance.reciters.firstWhere(
        (r) => r.id == settings.reciterId,
        orElse: () => AppData.instance.reciters.first);
    final reciterAvailable = activeReciter.has(widget.surahId);
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final surah = AppData.instance.surah(widget.surahId);
    final session = settings.sessionStart;
    final last = settings.lastRead;
    final audio = scope.audio;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(surah.name),
            Text(
              '${surah.place} · ${arNum(surah.verses)} آيات · صفحة ${arNum(surah.pageStart)} من ${arNum(604)}',
              style:
                  TextStyle(fontFamily: AppFonts.ui, fontSize: 10, color: muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'وقفت هنا',
            onPressed: () async {
              await settings.setLastRead(widget.surahId, _current);
              if (!mounted) return;
              setState(() => _marked = true);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'تم حفظ موضعك: ${surah.name} · آية ${arNum(_current)}',
                    style: const TextStyle(fontFamily: AppFonts.ui)),
                duration: const Duration(seconds: 2),
              ));
            },
            icon: Icon(_marked ? Icons.bookmark : Icons.bookmark_outline,
                color: gold),
          ),
        ],
      ),
      body: Column(
        children: [
          if (session != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'بدأت من: ${AppData.instance.surah(session.surah).name} · آية ${arNum(session.ayah)}',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10.5,
                        color: muted),
                  ),
                  Text(
                    'وقفت عند: ${surah.name} · آية ${arNum(last?.ayah ?? _current)}',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10.5,
                        color: gold),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: gold.withValues(alpha: 0.18)),
              ),
              child: Column(
                children: [
                  _SurahBand(surah: surah, gold: gold, muted: muted),
                  _PlayerBar(surahId: widget.surahId, surahName: surah.name),
                  Expanded(
                    child: ScrollablePositionedList.builder(
                      itemScrollController: _scroll,
                      itemPositionsListener: _positions,
                      itemCount: _ayahs.length,
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: RichText(
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: AppFonts.quran,
                              fontSize: 24 * settings.fontScale,
                              height: 2.0,
                              wordSpacing: -3,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            children: [
                              TextSpan(text: '${_ayahs[i]} '),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Text('\u06DD${arNum(i + 1)}',
                                    style: TextStyle(
                                        fontFamily: AppFonts.quran,
                                        fontSize: 17 * settings.fontScale,
                                        color: gold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: gold,
                  child: IconButton(
                    onPressed: reciterAvailable ? _play : null,
                    icon: Icon(
                      audio.isPlaying && audio.surah == widget.surahId
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: const Color(0xFF0B241C),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _changeReciter(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                AppData.instance.reciters
                                    .firstWhere(
                                        (r) => r.id == settings.reciterId,
                                        orElse: () =>
                                            AppData.instance.reciters.first)
                                    .name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontFamily: AppFonts.display,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(Icons.expand_more, size: 15, color: muted),
                          ],
                        ),
                      ),
                      Text(
                        !reciterAvailable
                            ? 'التلاوة مش متاحة للسورة دي عند القارئ ده'
                            : audio.error ??
                                (audio.isLoading
                                    ? 'بجيب التلاوة...'
                                    : 'تلاوة مرتّلة'),
                        style: TextStyle(fontSize: 10.5, color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      settings.setFontScale(settings.fontScale - 0.1),
                  icon: Icon(Icons.text_decrease, color: muted),
                ),
                IconButton(
                  onPressed: () =>
                      settings.setFontScale(settings.fontScale + 0.1),
                  icon: Icon(Icons.text_increase, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _SurahBand extends StatelessWidget {
  const _SurahBand(
      {required this.surah, required this.gold, required this.muted});

  final dynamic surah;
  final Color gold;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: Container(
                      height: 1,
                      color: gold.withValues(alpha: 0.35))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Transform.rotate(
                  angle: 0.785,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                        border: Border.all(color: gold, width: 1)),
                  ),
                ),
              ),
              Expanded(
                  child: Container(
                      height: 1,
                      color: gold.withValues(alpha: 0.35))),
            ],
          ),
          const SizedBox(height: 6),
          Text('سُورَةُ ${surah.name}',
              style: TextStyle(
                  fontFamily: AppFonts.quran, fontSize: 21, color: gold)),
          Text(
              '${surah.place} · ${arNum(surah.verses)} آيات · رقم ${arNum(surah.id)}',
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 9.5, color: muted)),
          const SizedBox(height: 6),
          Container(height: 1, color: gold.withValues(alpha: 0.35)),
        ],
      ),
    );
  }
}

/// شريط التلاوة: تشغيل/إيقاف، شريط تقدّم بيتسحب، والوقت الحالي والمدة.
class _PlayerBar extends StatelessWidget {
  const _PlayerBar({required this.surahId, required this.surahName});

  final int surahId;
  final String surahName;

  static String _fmt(Duration d) {
    final m = arNum(d.inMinutes.remainder(60));
    final sec = arNum(d.inSeconds.remainder(60)).padLeft(2, '٠');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final audio = scope.audio;
    final s = scope.settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final active = audio.surah == surahId;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
      child: Row(
        children: [
          IconButton(
            tooltip: audio.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
            onPressed: () async {
              final reciter = AppData.instance.reciters.firstWhere(
                  (r) => r.id == s.reciterId,
                  orElse: () => AppData.instance.reciters.first);
              await audio.toggle(reciter, surahId, surahName: surahName);
            },
            icon: Icon(
                audio.isPlaying && active
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_fill,
                size: 34,
                color: gold),
          ),
          Expanded(
            child: StreamBuilder<Duration?>(
              stream: audio.durationStream,
              builder: (context, durSnap) {
                final total = durSnap.data;
                return StreamBuilder<Duration>(
                  stream: audio.positionStream,
                  builder: (context, posSnap) {
                    final pos = posSnap.data ?? Duration.zero;
                    final max = (total ?? Duration.zero).inMilliseconds.toDouble();
                    final value = pos.inMilliseconds
                        .clamp(0, max <= 0 ? 1 : max.toInt())
                        .toDouble();
                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 2.5,
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6),
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 12),
                          ),
                          child: Slider(
                            value: value,
                            min: 0,
                            max: max <= 0 ? 1 : max,
                            activeColor: gold,
                            inactiveColor: gold.withValues(alpha: 0.2),
                            onChanged: max <= 0
                                ? null
                                : (v) => audio.seek(
                                    Duration(milliseconds: v.round())),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_fmt(pos),
                                  style:
                                      TextStyle(fontSize: 10, color: muted)),
                              Text(total == null ? '—' : _fmt(total),
                                  style:
                                      TextStyle(fontSize: 10, color: muted)),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
