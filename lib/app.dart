import 'services/notifications.dart';
import 'package:flutter/material.dart';

import 'data/settings.dart';
import 'data/cities.dart';
import 'services/audio_service.dart';
import 'services/power.dart';
import 'services/system.dart';
import 'services/prayer_service.dart';
import 'services/update_checker.dart';
import 'ui/screens/adhkar_screens.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/khatma_screen.dart';
import 'ui/screens/more_screen.dart';
import 'ui/screens/quran_list_screen.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/tasbih_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets/dedication_card.dart';
import 'ui/widgets/nav_icons.dart';
import 'ui/widgets/update_bar.dart';

/// يوصل الإعدادات والخدمات لكل الشاشات.
class AppScope extends InheritedNotifier<Settings> {
  const AppScope({
    super.key,
    required Settings settings,
    required this.prayerService,
    required this.audio,
    required super.child,
  }) : super(notifier: settings);

  final PrayerService prayerService;
  final AudioService audio;

  Settings get settings => notifier!;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;
}

class SakinaApp extends StatefulWidget {
  const SakinaApp({super.key, required this.settings});

  final Settings settings;

  @override
  State<SakinaApp> createState() => _SakinaAppState();
}

class _SakinaAppState extends State<SakinaApp>
    with WidgetsBindingObserver {
  late final PrayerService _prayerService;
  late final UpdateChecker _updates;
  final AudioService _audio = AudioService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _prayerService = PrayerService(widget.settings.prefs);
    _updates = UpdateChecker(widget.settings.prefs);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.settings.reloadFromDisk().then((_) {
        if (!widget.settings.overlayOn) SystemBridge.stopOverlay();
      });
      // إعادة تسليح الأذان كل ما التطبيق يرجع للمقدمة.
      if (widget.settings.prayersOn) {
        Notifications.reschedulePrayers(
            lat: widget.settings.latitude, lon: widget.settings.longitude);
      }
      // فحص التحديث عند رجوع التطبيق للمقدمة (مرة كل ربع ساعة على الأكثر).
      _updates.checkIfDue();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: widget.settings,
      prayerService: _prayerService,
      audio: _audio,
      child: AnimatedBuilder(
        animation: widget.settings,
        builder: (context, _) => MaterialApp(
          title: 'مغفرة',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.settings.themeMode,
          locale: const Locale('ar'),
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: _SplashGate(updates: _updates),
        ),
      ),
    );
  }
}

/// يعرض شاشة البداية مرة واحدة، وبعدها الشاشة الرئيسية.
class _SplashGate extends StatefulWidget {
  const _SplashGate({required this.updates});

  final UpdateChecker updates;

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    if (_done) return RootScaffold(updates: widget.updates);
    return SplashScreen(
      onDone: () {
        if (mounted) setState(() => _done = true);
      },
    );
  }
}

class RootScaffold extends StatefulWidget {
  const RootScaffold({super.key, required this.updates});

  final UpdateChecker updates;

  @override
  State<RootScaffold> createState() => _RootScaffoldState();
}

class _RootScaffoldState extends State<RootScaffold> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scope = context.findAncestorWidgetOfExactType<AppScope>();
      final settings = scope?.settings;
      if (settings == null) return;
      // إعادة تسليح تنبيه الصلاة على النبي (دفعة الـ٢٤ ساعة) كل ما التطبيق يفتح.
      if (settings.morningAdhkarOn ||
          settings.eveningAdhkarOn ||
          settings.kahfOn) {
        Notifications.scheduleAdhkarReminders(
          morning: settings.morningAdhkarOn,
          evening: settings.eveningAdhkarOn,
          kahf: settings.kahfOn,
        );
      }
      if (settings.salawatOn) {
        Notifications.scheduleSalawat(settings.salawatMinutes);
      }
      // خدمة أمامية عشان التنبيهات توصل والتطبيق مقفول.
      if (settings.keepAliveOn) {
        SystemBridge.startKeepAlive();
      }
      // الشريط العائم لو مفعّل والصلاحية موجودة.
      if (settings.overlayOn) {
        SystemBridge.canDrawOverlays().then((ok) {
          if (ok) SystemBridge.startOverlay(overlayTexts(), settings.overlaySeconds);
        });
      }
      // تحديد المكان من موقع الجهاز أول مرة، وما بيسألش تاني.
      // الإحداثيات المحفوظة هي إحداثيات الجهاز نفسها، والاسم لافتة للعرض بس.
      if (!settings.locationAsked) {
        SystemBridge.requestLocationPermission().then((granted) async {
          await settings.setLocationAsked();
          if (!granted) {
            await settings.setNoDeviceFix();
            return;
          }
          // بنطلب تحديد واحد طازج، مش آخر تحديد معروف.
          final loc = await SystemBridge.getFreshLocation();
          if (loc == null || loc['found'] != true) {
            await settings.setNoDeviceFix();
            return;
          }
          final lat = (loc['lat'] as num).toDouble();
          final lon = (loc['lon'] as num).toDouble();
          // إحداثيات فاسدة (صفر أو بره النطاق) ما تتخزّنش أصلًا.
          if (lat == 0 && lon == 0) {
            await settings.setNoDeviceFix();
            return;
          }
          if (lat.abs() > 90 || lon.abs() > 180) {
            await settings.setNoDeviceFix();
            return;
          }
          final fresh = loc['fresh'] == true;
          var label = '';
          final g = await SystemBridge.reverseGeocode(lat, lon);
          if (g != null && g['ok'] == true) {
            for (final k in ['subLocality', 'locality', 'subAdminArea', 'adminArea']) {
              final v = g[k];
              if (v is String && v.trim().isNotEmpty) {
                label = v.trim();
                break;
              }
            }
          }
          if (label.isEmpty) label = nearestCity(lat, lon).name;
          await settings.setDetectedCity(label, lat, lon, fresh: fresh);
        });
      }
      // إذن التنبيهات: بنسأل أول تشغيل، مش لما يدوس على زرار بس.
      if (!settings.notifAsked) {
        Notifications.requestPermission().then((ok) async {
          await settings.setNotifAsked(ok);
        });
      }
      // استثناء البطارية: بنسأل مرة واحدة بس.
      if (!settings.batteryAsked) {
        Future.delayed(const Duration(seconds: 3), () async {
          if (!context.mounted) return;
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('خلّي التنبيهات توصل في وقتها',
                  style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
              content: const Text(
                'عشان الأذان والصلاة على النبي يوصلوا في وقتهم والتطبيق مقفول، '
                'محتاجين نستثني التطبيق من تحسين البطارية. هتفتح شاشة وتختار «سماح».',
                style: TextStyle(fontSize: 12.5, height: 1.8),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('بعدين'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('تمام'),
                ),
              ],
            ),
          );
          await settings.setBatteryAsked();
          if (ok == true) await Power.requestIgnoreBattery();
        });
      }
      if (kDedicationEnabled && !settings.dedicationSeen) {
        showDedicationDialog(context, settings);
      }
      // أول فحص للتحديث بعد ما الشاشة الأولى تقوم.
      widget.updates.checkIfDue();
    });
  }

  static const _titles = ['الرئيسية', 'المصحف', 'الختمة', 'السبحة', 'المزيد'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const QuranListScreen(),
      const KhatmaScreen(),
      const TasbihScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: IndexedStack(index: _index, children: pages)),
            // شريط التحديث تحت المحتوى وفوق شريط التنقل، مش فوقه.
            UpdateBar(checker: widget.updates),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: AppNavIcon(kind: AppNavKind.home, color: AppColors.darkMuted),
              selectedIcon: AppNavIcon(kind: AppNavKind.home, color: AppColors.gold),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: AppNavIcon(kind: AppNavKind.mushaf, color: AppColors.darkMuted),
              selectedIcon: AppNavIcon(kind: AppNavKind.mushaf, color: AppColors.gold),
              label: 'المصحف'),
          NavigationDestination(
              icon: AppNavIcon(kind: AppNavKind.khatma, color: AppColors.darkMuted),
              selectedIcon: AppNavIcon(kind: AppNavKind.khatma, color: AppColors.gold),
              label: 'الختمة'),
          NavigationDestination(
              icon: AppNavIcon(kind: AppNavKind.tasbih, color: AppColors.darkMuted),
              selectedIcon: AppNavIcon(kind: AppNavKind.tasbih, color: AppColors.gold),
              label: 'السبحة'),
          NavigationDestination(
              icon: AppNavIcon(kind: AppNavKind.more, color: AppColors.darkMuted),
              selectedIcon: AppNavIcon(kind: AppNavKind.more, color: AppColors.gold),
              label: 'المزيد'),
        ],
      ),
    );
  }

  String get title => _titles[_index];
}

/// فتح شاشة الأذكار من أي مكان.
void openAdhkar(BuildContext context, {int? chapter}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => AdhkarListScreen(initialChapter: chapter),
  ));
}
