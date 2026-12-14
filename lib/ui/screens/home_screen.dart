import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../../core/models.dart';
import '../../core/prayer_logic.dart';
import '../../core/qibla.dart';
import '../../data/app_data.dart';
import '../../services/notifications.dart';
import '../../services/prayer_calc.dart';
import '../theme.dart';
import '../widgets/daily_card.dart';
import 'adhkar_screens.dart';
import 'quran_reader_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PrayerTimes? _times;
  String? _error;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final now = DateTime.now();

    // ١) الحساب على الجهاز أولًا: بيشتغل من غير إنترنت ومن أول فتحة.
    final local = const PrayerCalc()
        .timesFor(date: now, lat: s.latitude, lon: s.longitude);
    final (hd, hm, hy) = tabularHijri(now);
    final localWithHijri = PrayerTimes(
      fajr: local.fajr,
      sunrise: local.sunrise,
      dhuhr: local.dhuhr,
      asr: local.asr,
      maghrib: local.maghrib,
      isha: local.isha,
      hijriDay: hd,
      hijriMonth: hm,
      hijriYear: hy,
    );
    if (mounted) {
      setState(() {
        _times = localWithHijri;
        _error = null;
      });
    }

    // ٢) الجدولة فورًا بالمواقيت المحلية، قبل أي محاولة شبكة.
    //    عشان الأذان يتظبط من أول ثانية حتى لو النت واقف أو بطيء.
    if (s.prayersOn) {
      await Notifications.schedulePrayers(localWithHijri,
          prePrayer: s.prePrayerOn,
          adhanFile: s.adhanFile,
          lat: s.latitude,
          lon: s.longitude);
    }

    // ٣) الشبكة في الخلفية للتاريخ الهجري الرسمي بس. مش بنستناها، وفشلها
    //    صامت تمامًا، والأذان مش معتمد عليها في أي حاجة.
    unawaited(_refreshHijriFromNetwork(scope, now, s.latitude, s.longitude));
  }

  Future<void> _refreshHijriFromNetwork(
      AppScope scope, DateTime now, double lat, double lon) async {
    try {
      final t = await scope.prayerService.timesFor(day: now, lat: lat, lon: lon);
      if (t != null && mounted) setState(() => _times = t);
    } catch (_) {
      // مفيش نت أو الخدمة وقعت: الحساب المحلي شغال، مفيش أي أثر.
    }
  }

  String _coordKey = '';

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final key = '${s.latitude},${s.longitude}';
    if (key != _coordKey) {
      _coordKey = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
    final now = DateTime.now();
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.cityName,
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 13,
                          color: muted)),
                  const SizedBox(height: 3),
                  Text(
                      _times == null
                          ? '...'
                          : hijriLabel(_times!.hijriDay, _times!.hijriMonth,
                              _times!.hijriYear),
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 11,
                          color: gold)),
                ],
              ),
              IconButton(
                onPressed: () => s.setThemeMode(
                    isDark ? ThemeMode.light : ThemeMode.dark),
                icon: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: gold),
              ),
            ],
          ),
          _NextPrayerCard(times: _times, now: now, error: _error),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                    child: _QiblaCard(
                        bearing: qiblaBearing(s.latitude, s.longitude))),
                const SizedBox(width: 12),
                Expanded(
                  child: _TasbihCard(
                    count: s.tasbihCount,
                    onReset: () => s.setTasbihCount(0),
                    onTap: () => s.setTasbihCount(s.tasbihCount + 1),
                    onOpen: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => Scaffold(
                              appBar: AppBar(title: const Text('السبحة')),
                              body: const TasbihScreen(),
                            ))),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _WirdCard(settings: s),
          const SizedBox(height: 12),
          const DailyCard(),
          const SizedBox(height: 12),
          _DhikrCard(now: now),
          const SizedBox(height: 12),
          Expanded(
            child: _SalawatCard(
              count: s.salawatCount,
              onTap: () => s.setSalawatCount(s.salawatCount + 1),
              onReset: () => s.setSalawatCount(0),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.18)),
      ),
      child: child,
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({required this.times, required this.now, this.error});

  final PrayerTimes? times;
  final DateTime now;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final text = Theme.of(context).colorScheme.onSurface;
    if (times == null) {
      return _CardShell(
        child: Text(error ?? 'بجيب المواقيت...',
            style: TextStyle(fontFamily: AppFonts.ui, color: muted)),
      );
    }
    final next = nextPrayer(times!, now);
    return _CardShell(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الصلاة القادمة',
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 11, color: muted)),
          const SizedBox(height: 2),
          Text(next.name,
              style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: gold,
                  height: 1.2)),
          Text(remainingPhrase(until(next, now)),
              style: TextStyle(fontFamily: AppFonts.ui, fontSize: 13, color: muted)),
          const SizedBox(height: 14),
          Divider(color: gold.withValues(alpha: 0.2), height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: times!.prayers.map((p) {
              final on = p.name == next.name;
              return Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(arClock(p.at.hour, p.at.minute),
                        maxLines: 1,
                        style: TextStyle(
                            fontFamily: AppFonts.ui,
                            fontSize: 12,
                            fontWeight:
                                on ? FontWeight.bold : FontWeight.normal,
                            color: on ? gold : text)),
                  ),
                  const SizedBox(height: 3),
                  Text(p.name,
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 10.5,
                          color: on ? gold : muted)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _QiblaCard extends StatelessWidget {
  const _QiblaCard({required this.bearing});
  final double bearing;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return _CardShell(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('اتجاه القبلة',
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 10.5, color: muted)),
          Row(
            children: [
              Transform.rotate(
                angle: bearing * math.pi / 180,
                child: Icon(Icons.navigation_outlined, color: gold, size: 22),
              ),
              const SizedBox(width: 6),
              Text('${arNum(bearing.round())}°',
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface)),
            ],
          ),
          Text(bearingLabel(bearing),
              style: TextStyle(fontSize: 11, color: muted)),
        ],
      ),
    );
  }
}

class _TasbihCard extends StatelessWidget {
  const _TasbihCard(
      {required this.count,
      required this.onTap,
      required this.onOpen,
      required this.onReset});

  final int count;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onOpen,
      child: _CardShell(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('السبحة',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10.5,
                        color: muted)),
                if (count > 0)
                  InkWell(
                    onTap: onReset,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(Icons.refresh, size: 15, color: muted),
                    ),
                  ),
              ],
            ),
            if (count == 0)
              Row(
                children: [
                  Icon(Icons.touch_app_outlined, size: 20, color: gold),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text('اضغط للعدّ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 13,
                            color: gold)),
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(arNum(count),
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface)),
                  const SizedBox(width: 4),
                  Text('تسبيحة',
                      style: TextStyle(fontSize: 11, color: muted)),
                ],
              ),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (count % 33) / 33,
                minHeight: 5,
                backgroundColor: gold.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(gold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WirdCard extends StatelessWidget {
  const _WirdCard({required this.settings});
  final dynamic settings;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final text = Theme.of(context).colorScheme.onSurface;
    final plan = settings.khatma;
    final now = DateTime.now();
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ورد القرآن النهاردة',
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: text)),
              if (plan != null)
                Text('يوم ${arNum(plan.currentDay(now))} من ${arNum(plan.totalDays)}',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10.5,
                        color: gold)),
            ],
          ),
          const SizedBox(height: 8),
          if (plan == null)
            Text('مفيش ختمة مفتوحة. افتح تبويب الختمة وحدّد تحب تختم في كام يوم.',
                style: TextStyle(fontSize: 11.5, color: muted))
          else
            Builder(builder: (context) {
              final day = plan.dayPlan(plan.currentDay(now));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('صفحة ${arNum(day.fromPage)} – ${arNum(day.toPage)}',
                      style: TextStyle(fontSize: 11.5, color: muted)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: plan.progress,
                      minHeight: 6,
                      backgroundColor: gold.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(gold),
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}


class _DhikrCard extends StatefulWidget {
  const _DhikrCard({required this.now});
  final DateTime now;

  @override
  State<_DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<_DhikrCard> {
  Timer? _timer;
  int _index = 0;

  /// أذكار الصباح والمساء من حصن المسلم (الباب ٢٧) كما هي في ملف الأذكار.
  List<DhikrItem> get _items {
    for (final c in AppData.instance.adhkar) {
      if (c.n == 27 && c.items.isNotEmpty) return c.items;
    }
    return const <DhikrItem>[];
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      final items = _items;
      if (!mounted || items.isEmpty) return;
      setState(() => _index = (_index + 1) % items.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final items = _items;
    final has = items.isNotEmpty;
    final body = has ? items[_index % items.length].text : '';

    return _CardShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('ذكر الوقت الحالي · أذكار الصباح والمساء',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10.5,
                        color: gold)),
              ),
              if (has)
                Text('${arNum(_index + 1)}/${arNum(items.length)}',
                    style: TextStyle(fontSize: 9.5, color: muted)),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 650),
            child: Text(
              body,
              key: ValueKey<int>(_index),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: AppFonts.naskh,
                  fontSize: 20,
                  height: 1.95,
                  color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('من حصن المسلم',
                  style: TextStyle(fontSize: 10, color: muted)),
              TextButton(
                onPressed: () => openAdhkar(context),
                child: Text('كل الأذكار',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 11,
                        color: gold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _SalawatCard extends StatelessWidget {
  const _SalawatCard(
      {required this.count, required this.onTap, required this.onReset});

  final int count;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Text('الصلاة على النبي',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                if (count > 0)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: onReset,
                    icon: Icon(Icons.restart_alt, size: 16, color: muted),
                  ),
              ]),
              Text(count == 0 ? 'لسه ما صلّيتش النهاردة' : '${arNum(count)} مرة النهاردة',
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 10.5,
                      color: gold)),
            ],
          ),
          Expanded(
            child: Center(
              child: Text(
                'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: AppFonts.naskh,
                    fontSize: 19,
                    height: 1.9,
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: const Color(0xFF0B241C),
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: onTap,
              child: Text('صلِّ على النبي',
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 6),
          Text('تنبيه دوري بالصلاة على النبي من الإعدادات',
              style: TextStyle(fontSize: 9.5, color: muted)),
        ],
      ),
    );
  }
}
