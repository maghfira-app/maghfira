import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../app.dart';
import '../../core/arabic.dart';
import '../../core/models.dart';
import '../../data/app_data.dart';
import '../../services/notifications.dart';
import '../../services/prayer_calc.dart';
import '../../data/cities.dart';
import '../../services/power.dart';
import '../../services/system.dart';
import '../../services/prayer_service.dart';
import '../theme.dart';
import 'worship_screen.dart';
import '../widgets/reciter_picker.dart';
import 'adhkar_screens.dart';
import 'dedication_screen.dart';
import 'hadith_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final themeMode = Theme.of(context).brightness;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text('المزيد',
            style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        _SectionTitle('المظهر'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.brightness_6_outlined, color: gold),
                title: Text('وضع العرض',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                trailing: DropdownButton<ThemeMode>(
                  value: s.themeMode,
                  dropdownColor: Theme.of(context).cardTheme.color,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: ThemeMode.system, child: Text('تلقائي')),
                    DropdownMenuItem(value: ThemeMode.light, child: Text('نهاري')),
                    DropdownMenuItem(value: ThemeMode.dark, child: Text('ليلي')),
                  ],
                  onChanged: (m) => m == null ? null : s.setThemeMode(m),
                ),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.format_size, color: gold),
                title: Text('حجم خط المصحف',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Slider(
                  value: s.fontScale,
                  min: 0.8,
                  max: 1.8,
                  divisions: 10,
                  activeColor: gold,
                  label: arNum((s.fontScale * 100).round()),
                  onChanged: (v) => s.setFontScale(v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionTitle('المدينة والقارئ'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.my_location, color: gold),
                title: Text(
                    s.cityName.isEmpty
                        ? 'لسه محددناش مكانك'
                        : 'مكانك: ${s.cityName}',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  s.cityManual
                      ? 'محدد يدويًا — دوس لتحديده من الموقع'
                      : !s.hasDeviceFix
                          ? 'مفيش تحديد من الجهاز — المواقيت محسوبة على '
                              'المرج، القاهرة. دوس لتحديد مكانك'
                          : s.locationFresh
                              ? 'من موقع الموبايل دلوقتي — دوس لتحديثه'
                              : 'من آخر تحديد معروف على الجهاز — دوس لتحديثه',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => _detectCity(context, scope),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.edit_location_alt_outlined, color: gold),
                title: Text('اكتب المدينة بنفسك',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('لو الموقع مقفول أو مش لاقيين مدينتك',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => _manualCity(context, scope),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              SwitchListTile(
                secondary: Icon(Icons.power_settings_new, color: gold),
                title: Text('تشغيل مستمر في الخلفية',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  'بيفضل شغال بعد ما تقفل التطبيق عشان الأذان والصلاة على النبي يوصلوا في وقتهم',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                value: s.keepAliveOn,
                activeThumbColor: gold,
                onChanged: (v) async {
                  await s.setKeepAliveOn(v);
                  if (v) {
                    await SystemBridge.startKeepAlive();
                  } else {
                    await SystemBridge.stopKeepAlive();
                  }
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              SwitchListTile(
                secondary: Icon(Icons.push_pin_outlined, color: gold),
                title: Text('شريط ذكر عائم فوق الشاشة',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  'بيظهر ذكر أو دعاء أو آية فوق التطبيقات التانية، وتقدر تسحبه أو تقفله',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                value: s.overlayOn,
                activeThumbColor: gold,
                onChanged: (v) => _toggleOverlay(context, scope, v),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              if (s.notifAsked && !s.notifGranted)
                ListTile(
                  leading: const Icon(Icons.notifications_off_outlined,
                      color: Color(0xFFC0392B)),
                  title: const Text('التنبيهات مقفولة — الأذان مش هيشتغل',
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 13,
                          color: Color(0xFFC0392B))),
                  subtitle: Text(
                    'من غير إذن التنبيهات مفيش أذان ولا تنبيه. دوس عشان تسمح بيه',
                    style: TextStyle(fontSize: 10.5, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_left, color: muted),
                  onTap: () async {
                    final ok = await Notifications.requestPermission();
                    await s.setNotifAsked(ok);
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('لسه مقفولة. افتح إعدادات الموبايل ← '
                              'التطبيقات ← مغفرة ← التنبيهات واسمح بيها')));
                    }
                  },
                ),
              ListTile(
                leading: Icon(Icons.notifications_active_outlined, color: gold),
                title: Text('الاستماع إلى الأذان الآن',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  'هيجيب أذان حقيقي بعد ١٠ ثواني بنفس صوت القناة المجدولة',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: Icon(Icons.chevron_left, size: 18, color: muted),
                onTap: () async {
                  final ok = await Notifications.requestPermission();
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('لازم تسمح بالتنبيهات الأول')));
                    return;
                  }
                  final done = await Notifications.testAdhan(s.adhanFile);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(done
                        ? 'اتظبط. استنى ١٠ ثواني والأذان هيشتغل'
                        : 'الجدولة فشلت: ${Notifications.lastScheduleError ?? "سبب غير معروف"}'),
                    duration: const Duration(seconds: 6),
                  ));
                },
              ),
              FutureBuilder<int>(
                future: Notifications.pendingCount(),
                builder: (context, snap) {
                  final n = snap.data;
                  return ListTile(
                    dense: true,
                    leading: Icon(Icons.list_alt, size: 18, color: muted),
                    title: Text(
                      n == null
                          ? 'بقرأ التنبيهات المجدولة…'
                          : n < 0
                              ? 'مش قادر أقرأ التنبيهات المجدولة'
                              : 'التنبيهات المجدولة عند النظام: ${arNum(n)}',
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                    subtitle: Text(
                      Notifications.lastScheduleError == null
                          ? 'لو الرقم صفر، يبقى مفيش أذان متجدول أصلاً'
                          : 'آخر خطأ في الجدولة: ${Notifications.lastScheduleError}',
                      style: TextStyle(fontSize: 10, color: muted),
                    ),
                  );
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.record_voice_over_outlined, color: gold),
                title: Text('القارئ',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  AppData.instance.reciters
                      .firstWhere((r) => r.id == s.reciterId,
                          orElse: () => AppData.instance.reciters.first)
                      .name,
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => _pickReciter(context, scope),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionTitle('التنبيهات'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: s.prayersOn,
                activeThumbColor: gold,
                title: Text('الأذان عند دخول الوقت',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  s.prayersOn
                      ? 'بيشتغل حتى لو التطبيق مقفول'
                      : 'مقفول — مفيش أذان هيشتغل',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                onChanged: (v) async {
                  if (v) await Notifications.requestPermission();
                  await s.setPrayers(v);
                  if (v) {
                    // حساب محلي فوري: مفيش أذان معتمد على الشبكة.
                    final times = const PrayerCalc().timesFor(
                      date: DateTime.now(),
                      lat: s.latitude,
                      lon: s.longitude,
                    );
                    await Notifications.schedulePrayers(times,
                        prePrayer: s.prePrayerOn,
                        adhanFile: s.adhanFile,
                        lat: s.latitude,
                        lon: s.longitude);
                  } else {
                    await Notifications.cancelPrayers();
                  }
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              SwitchListTile(
                value: s.prePrayerOn,
                activeThumbColor: gold,
                title: Text('تنبيه قبل الصلاة بـ٥ دقايق',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                    s.prayersOn
                        ? 'تنبيه قبل الأذان بخمس دقايق'
                        : 'شغّل تنبيه مواقيت الصلاة الأول',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                onChanged: s.prayersOn
                    ? (v) async {
                  if (v) {
                    final ok = await Notifications.requestPermission();
                    if (!ok) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('لازم تسمح بالتنبيهات من إعدادات '
                                  'الموبايل عشان التنبيه يشتغل')),
                        );
                      }
                      return;
                    }
                  }
                  await s.setPrePrayer(v);
                  await Notifications.reschedulePrayers(lat: s.latitude, lon: s.longitude);
                }
                    : null,
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              SwitchListTile(
                value: s.morningAdhkarOn,
                activeThumbColor: gold,
                title: Text('تذكير أذكار الصباح',
                    style:
                        TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('كل يوم ٦:٣٠ صباحًا',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                onChanged: (v) =>
                    _toggleAdhkar(context, s, 'morningAdhkarOn', v),
              ),
              SwitchListTile(
                value: s.eveningAdhkarOn,
                activeThumbColor: gold,
                title: Text('تذكير أذكار المساء',
                    style:
                        TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('كل يوم ٦:٣٠ مساءً',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                onChanged: (v) =>
                    _toggleAdhkar(context, s, 'eveningAdhkarOn', v),
              ),
              SwitchListTile(
                value: s.kahfOn,
                activeThumbColor: gold,
                title: Text('تذكير سورة الكهف',
                    style:
                        TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('كل جمعة ٩:٠٠ صباحًا',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                onChanged: (v) => _toggleAdhkar(context, s, 'kahfOn', v),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.checklist, color: gold),
                title: Text('متابعة العبادة',
                    style:
                        TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('الصلوات، الورد، والصيام',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const WorshipScreen())),
              ),
              ListTile(
                leading: Icon(Icons.volume_up_outlined, color: gold),
                title: Text('صوت الأذان',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                    AppData.instance.adhan
                        .firstWhere((a) => a.file == s.adhanFile,
                            orElse: () => AppData.instance.adhan.first)
                        .name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () async {
                  final picked = await showDialog<AdhanOption>(
                    context: context,
                    builder: (ctx) => const _AdhanPickerDialog(),
                  );
                  if (picked == null) return;
                  await s.setAdhanFile(picked.file);
                  await Notifications.reschedulePrayers(
                      adhanFile: picked.file, lat: s.latitude, lon: s.longitude);
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              SwitchListTile(
                value: s.salawatOn,
                activeThumbColor: gold,
                title: Text('تنبيه الصلاة على النبي ﷺ',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('كل ${arNum(s.salawatMinutes)} دقيقة',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                onChanged: (v) async {
                  if (v) {
                    final ok = await Notifications.requestPermission();
                    if (!ok) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('لازم تسمح بالتنبيهات من إعدادات '
                                  'الموبايل عشان التنبيه يشتغل')),
                        );
                      }
                      return;
                    }
                  }
                  await s.setSalawat(v, s.salawatMinutes);
                  if (v) {
                    await Notifications.scheduleSalawat(s.salawatMinutes);
                  } else {
                    await Notifications.cancelSalawat();
                  }
                },
              ),
              ListTile(
                title: Text('المدة بين التنبيهين',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Slider(
                  value: s.salawatMinutes.toDouble().clamp(1, 240),
                  min: 1,
                  max: 240,
                  divisions: 239,
                  activeColor: gold,
                  label: arNum(s.salawatMinutes),
                  onChanged: (v) => s.setSalawat(s.salawatOn, v.round()),
                  onChangeEnd: (v) async {
                    if (s.salawatOn) {
                      await Notifications.scheduleSalawat(v.round());
                    }
                  },
                ),
              ),
              ListTile(
                dense: true,
                leading: Icon(Icons.schedule, size: 18, color: muted),
                title: Text(
                  'التغطية المتاحة دلوقتي: ${coverageText(Notifications.salawatCoverage(s.salawatMinutes))}',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
                subtitle: Text(
                  'لو خلصت، بتتجدّد أول ما تفتح التطبيق. كل ما المدة تبقى أطول، التغطية تبقى أطول.',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ),
              FutureBuilder<bool>(
                future: Notifications.refreshExactPermission(),
                builder: (context, snap) {
                  if (snap.data != false) return const SizedBox.shrink();
                  return ListTile(
                    leading: Icon(Icons.alarm_off, color: gold),
                    title: Text('التنبيهات الدقيقة مقفولة',
                        style: TextStyle(
                            fontFamily: AppFonts.display, fontSize: 13)),
                    subtitle: Text(
                      'من غيرها التنبيه ممكن يتأخر. دوس هنا واختار «سماح».',
                      style: TextStyle(fontSize: 10.5, color: muted),
                    ),
                    trailing: Icon(Icons.chevron_left, size: 18, color: muted),
                    onTap: () async {
                      await Notifications.requestPermission();
                      await Notifications.refreshExactPermission();
                    },
                  );
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.battery_saver, color: gold),
                title: Text('تشغيل مستمر في الخلفية',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  'من غير الاستثناء ده، تنبيه الأذان ممكن يتأخر. اختار «سماح» في الشاشة اللي هتفتح.',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: Icon(Icons.chevron_left, size: 18, color: muted),
                onTap: () async {
                  await Power.requestIgnoreBattery();
                  if (!context.mounted) return;
                  final ok = await Power.isIgnoringBattery();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok
                        ? 'التطبيق مستثنى من تحسين البطارية'
                        : 'لسه مش مستثنى — تقدر تظبطها من إعدادات البطارية'),
                  ));
                },
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.self_improvement, color: gold),
                title: Text('تنبيه لو بعُدت عن التطبيق',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text(
                  s.inactivityDays == 0
                      ? 'متوقف'
                      : 'بعد ${daysPhrase(s.inactivityDays)}',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
                trailing: DropdownButton<int>(
                  value: s.inactivityDays,
                  dropdownColor: Theme.of(context).cardTheme.color,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('متوقف')),
                    DropdownMenuItem(value: 1, child: Text('يوم')),
                    DropdownMenuItem(value: 3, child: Text('٣ أيام')),
                    DropdownMenuItem(value: 7, child: Text('٧ أيام')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    await s.setInactivityDays(v);
                    await Notifications.scheduleInactivity(v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionTitle('المحتوى'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.auto_stories_outlined, color: gold),
                title: Text('الأذكار',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('${arNum(AppData.instance.adhkar.length)} بابًا',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const AdhkarListScreen())),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.menu_book_outlined, color: gold),
                title: Text('الأحاديث',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                subtitle: Text('واجهة تجريبية على بيانات من ويكي مصدر',
                    style: TextStyle(fontSize: 10.5, color: muted)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const HadithScreen())),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.info_outline, color: gold),
                title: Text('عن التطبيق والمصادر',
                    style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
                trailing: Icon(Icons.chevron_left, color: muted),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
              Divider(height: 1, color: gold.withValues(alpha: 0.15)),
              ListTile(
                leading: Icon(Icons.volunteer_activism_outlined, color: muted),
                title: Text('الإهداء',
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 12.5,
                        color: muted)),
                subtitle: Text('صدقة جارية على أرواحهم',
                    style: TextStyle(fontSize: 10, color: muted)),
                trailing: Icon(Icons.chevron_left, size: 16, color: muted),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (ctx) => DedicationScreen(
                      onContinue: () => Navigator.of(ctx).pop()),
                )),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'الوضع الحالي: ${themeMode == Brightness.dark ? 'ليلي' : 'نهاري'}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: muted),
        ),
      ],
    );
  }

  /// كتابة اسم المدينة يدويًا، مع جلب الإحداثيات من OpenStreetMap.
  Future<void> _manualCity(BuildContext context, AppScope scope) async {
    final s = scope.settings;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('اسم المدينة',
            style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(hintText: 'مثال: المنصورة'),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('حفظ')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeQueryComponent(name)}&format=json&limit=1&accept-language=ar');
      final res = await http.get(uri, headers: {
        'User-Agent': 'Maghfira/1.0 (prayer times location lookup)'
      });
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        if (list.isNotEmpty) {
          final first = list.first as Map<String, dynamic>;
          final lat = double.parse(first['lat'] as String);
          final lon = double.parse(first['lon'] as String);
          await s.setCity(name, '', lat, lon);
          // جدولة الأذان على المكان الجديد فورًا، بحساب محلي.
          if (s.prayersOn) {
            await Notifications.reschedulePrayers(lat: lat, lon: lon);
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تم ضبط المدينة على $name')),
            );
          }
          return;
        }
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش لاقي مدينة بالاسم ده، جرّب اسم تاني')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر البحث، اتأكد من الإنترنت')),
        );
      }
    }
  }


  Future<void> _detectCity(BuildContext context, AppScope scope) async {
    final s = scope.settings;
    final ok = await SystemBridge.hasLocationPermission() ||
        await SystemBridge.requestLocationPermission();
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('من غير إذن الموقع مش هقدر أحدد مكانك. '
                'تقدر تكتب المدينة بنفسك من الخيار اللي تحت.')));
      }
      return;
    }
    final loc = await SystemBridge.getFreshLocation();
    if (loc == null || loc['found'] != true) {
      await s.setNoDeviceFix();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('معرفتش أجيب موقعك دلوقتي. المواقيت محسوبة على '
                'المرج، القاهرة لحد ما تحدد مكانك أو تكتب مدينتك.')));
      }
      return;
    }
    final lat = (loc['lat'] as num).toDouble();
    final lon = (loc['lon'] as num).toDouble();
    final fresh = loc['fresh'] == true;
    if ((lat == 0 && lon == 0) || lat.abs() > 90 || lon.abs() > 180) {
      await s.setNoDeviceFix();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('الموقع اللي رجع من الجهاز مش سليم. جرّب تاني '
                'أو اكتب المدينة بنفسك.')));
      }
      return;
    }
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
    await s.setDetectedCity(label, lat, lon, fresh: fresh);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(fresh
              ? 'تم تحديد $label'
              : 'استخدمت آخر تحديد معروف على الجهاز: $label')));
    }
  }

  Future<void> _toggleOverlay(
      BuildContext context, AppScope scope, bool on) async {
    final s = scope.settings;
    if (!on) {
      await s.setOverlay(false, s.overlaySeconds);
      await SystemBridge.stopOverlay();
      return;
    }
    if (!await SystemBridge.canDrawOverlays()) {
      await SystemBridge.requestOverlayPermission();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('اختار «السماح بالعرض فوق التطبيقات التانية»، '
                'وبعدها ارجع وفعّل الشريط تاني.')));
      }
      return;
    }
    final items = overlayTexts();
    if (items.isEmpty) {
      await s.setOverlay(false, s.overlaySeconds);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('مفيش نصوص جاهزة للشريط دلوقتي، جرّب تفتح التطبيق تاني')));
      }
      return;
    }
    final ok = await SystemBridge.startOverlay(items, s.overlaySeconds);
    await s.setOverlay(ok, s.overlaySeconds);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('مش قادر أشغّل الشريط، جرّب تاني')));
    }
  }

  Future<void> _pickCity(BuildContext context, AppScope scope) async {
    final s = scope.settings;
    final cities = await showDialog<List<CityOption>>(
      context: context,
      builder: (_) => const CityDialog(),
    );
    if (cities == null || cities.isEmpty) return;
    await s.setCity(cities.first.name, cities.first.country, cities.first.lat,
        cities.first.lon);
    // جدولة جديدة على المكان الجديد على طول.
    if (s.prayersOn) {
      await Notifications.reschedulePrayers(
          lat: cities.first.lat, lon: cities.first.lon);
    }
  }

  Future<void> _toggleAdhkar(
      BuildContext context, dynamic s, String key, bool v) async {
    if (v) {
      final ok = await Notifications.requestPermission();
      if (!ok) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('لازم تسمح بالتنبيهات من إعدادات الموبايل '
                    'عشان التذكير يشتغل')),
          );
        }
        return;
      }
    }
    await s.setAdhkarReminder(key, v);
    await Notifications.scheduleAdhkarReminders(
      morning: s.morningAdhkarOn,
      evening: s.eveningAdhkarOn,
      kahf: s.kahfOn,
    );
  }

  Future<void> _pickReciter(BuildContext context, AppScope scope) async {
    final s = scope.settings;
    final id = await showReciterPicker(context);
    if (id != null) await s.setReciter(id);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, right: 4),
        child: Text(text,
            style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 11,
                color: AppTheme.muted(context))),
      );
}

class CityDialog extends StatefulWidget {
  const CityDialog({super.key});

  @override
  State<CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<CityDialog> {
  final TextEditingController _controller = TextEditingController();
  String _q = '';
  List<CityOption> _remote = const [];
  bool _loading = false;
  bool _failed = false;

  static const List<CityOption> _offline = [
    CityOption('القاهرة', 'Egypt', 30.0444, 31.2357),
    CityOption('الإسكندرية', 'Egypt', 31.2001, 29.9187),
    CityOption('الجيزة', 'Egypt', 30.0131, 31.2089),
    CityOption('شبرا الخيمة', 'Egypt', 30.1286, 31.2422),
    CityOption('بورسعيد', 'Egypt', 31.2653, 32.3019),
    CityOption('السويس', 'Egypt', 29.9668, 32.5498),
    CityOption('المنصورة', 'Egypt', 31.0409, 31.3785),
    CityOption('طنطا', 'Egypt', 30.7885, 31.0019),
    CityOption('الزقازيق', 'Egypt', 30.5877, 31.5020),
    CityOption('الإسماعيلية', 'Egypt', 30.5965, 32.2715),
    CityOption('دمياط', 'Egypt', 31.4165, 31.8133),
    CityOption('بنها', 'Egypt', 30.4667, 31.1833),
    CityOption('كفر الشيخ', 'Egypt', 31.1117, 30.9397),
    CityOption('دمنهور', 'Egypt', 31.0341, 30.4682),
    CityOption('الفيوم', 'Egypt', 29.3084, 30.8428),
    CityOption('المنيا', 'Egypt', 28.1099, 30.7503),
    CityOption('أسيوط', 'Egypt', 27.1809, 31.1837),
    CityOption('سوهاج', 'Egypt', 26.5591, 31.6957),
    CityOption('قنا', 'Egypt', 26.1551, 32.7160),
    CityOption('الأقصر', 'Egypt', 25.6872, 32.6396),
    CityOption('أسوان', 'Egypt', 24.0889, 32.8998),
    CityOption('الغردقة', 'Egypt', 27.2579, 33.8116),
    CityOption('شرم الشيخ', 'Egypt', 27.9158, 34.3299),
    CityOption('مرسى مطروح', 'Egypt', 31.3543, 27.2373),
    CityOption('العريش', 'Egypt', 31.1316, 33.7984),
    CityOption('الخارجة', 'Egypt', 25.4514, 30.5464),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final r = await fetchCities('Egypt');
      if (!mounted) return;
      setState(() {
        _remote = r;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  List<CityOption> get _results {
    final q = _q.trim();
    final seen = <String>{};
    final out = <CityOption>[];
    for (final c in [..._offline, ..._remote]) {
      if (q.isNotEmpty && !c.name.contains(q)) continue;
      if (seen.add(c.name)) out.add(c);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    final results = _results;
    return SimpleDialog(
      title: const Text('اختر المدينة',
          style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: TextField(
            controller: _controller,
            textAlign: TextAlign.right,
            onChanged: (v) => setState(() => _q = v),
            style: const TextStyle(fontFamily: AppFonts.ui, fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'اكتب اسم المدينة',
              hintStyle: TextStyle(fontFamily: AppFonts.ui, color: muted),
              prefixIcon: Icon(Icons.search, size: 18, color: muted),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        SizedBox(
          width: 300,
          height: 330,
          child: results.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('مفيش مدينة بالاسم ده. جرّب اسم تاني أو استخدم '
                        '«اكتب اسم المدينة» في الإعدادات.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: AppFonts.ui,
                            fontSize: 12,
                            color: muted)),
                  ),
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, [results[i]]),
                    child: Text(results[i].name,
                        style: const TextStyle(
                            fontFamily: AppFonts.display, fontSize: 13)),
                  ),
                ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Text('مفيش إنترنت — دي المدن الأساسية، وتقدر تكتب اسم مدينتك.',
                style: TextStyle(
                    fontFamily: AppFonts.ui, fontSize: 10.5, color: muted)),
          ),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final adhkarSource = AppData.instance.adhkarSource;

    Widget entry(String title, String body, {String? url}) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: gold)),
              const SizedBox(height: 3),
              Text(body, style: TextStyle(fontSize: 11.5, color: muted)),
              if (url != null) ...[
                const SizedBox(height: 2),
                Text(url,
                    style: TextStyle(
                        fontSize: 10,
                        color: muted,
                        decoration: TextDecoration.underline)),
              ],
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('الإصدار ١.٠.٨ · مغفرة',
              style: TextStyle(
                  fontFamily: AppFonts.ui, fontSize: 11.5, color: muted)),
          const SizedBox(height: 16),
          Text('المصادر',
              style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          entry(
            'صوت تنبيه الصلاة على النبي',
            'ملف صوتي قدّمه صاحب التطبيق بنفسه لاستخدامه كصوت التنبيه '
                '(٤.٥ ثانية، mp3). مضاف كملف صوتي داخل التطبيق '
                '(res/raw/salawat.mp3).'),
          entry(
            'أصوات الأذان',
            'كل تسجيل تحته اسم صاحبه وترخيصه والمصدر. الملفات نزلت من مصادرها '
                'واتفحصت قبل الإضافة.',
          ),
          for (final a in AppData.instance.adhan)
            entry('· ${a.name}',
                'الترخيص: ${a.licence}\nصاحبه: ${a.author}\nالمصدر: ${a.page}'),
          entry(
            'نص المصحف',
            'نص عثماني من مشروع تنزيل (Tanzil)، مرخّص بترخيص المشاع الإبداعي '
                'CC BY 3.0 مع الالتزام بعدم التعديل وذكر المصدر. تمت مقارنته '
                'آية بآية مع نص مؤسسة القرآن (quran.com) ولا فروق.',
            url: 'tanzil.net',
          ),
          entry(
            'الأذكار',
            '${adhkarSource['book']} — ${adhkarSource['author']}، منشور على '
                '${adhkarSource['publisher']}.',
            url: adhkarSource['url'] as String?,
          ),
          entry(
            'خط المصحف',
            'خط «عثماني حفص» من مجمع الملك فهد لطباعة المصحف الشريف (KFGQPC). '
                'رخصة المجمع تسمح بالاستخدام والنسخ والتوزيع مجانًا، بشرط عدم '
                'بيع الخط أو تعديله أو فكّه. الخط مضمّن كما هو بدون أي تعديل.',
          ),
          entry(
            'تخطيط صفحات المصحف',
            'أرقام السطور وحدود الصفحات من واجهة quran.com (verses/by_page)، '
                'وهي مطابقة لمصحف المدينة (٦٠٤ صفحة).',
            url: 'api.quran.com',
          ),
          entry(
            'أعداد تكرار الأذكار',
            'الأعداد اللي بتظهر جنب كل ذكر مأخوذة من مشروعين مفتوحين: '
                'HisnElMuslim (asellam) برخصة MIT، وIslamic-Pro-azkar-API '
                '(YousefAsalya) برخصة MIT. الذكر اللي المصدر ما ذكرش له عدد '
                'بيظهر من غير عدد ومن غير عدّاد.',
          ),
          entry(
            'مواقيت الصلاة والقبلة',
            'واجهة AlAdhan، بطريقة حساب الهيئة المصرية العامة للمساحة، '
                'واتجاه القبلة يُحسب على الجهاز من إحداثيات الكعبة.',
            url: 'aladhan.com',
          ),
          entry(
            'التلاوات',
            'تُبثّ من خوادم mp3quran.net المعلنة للاستخدام العام. حقوق كل '
                'تسجيل تبقى لصاحبه، ولا تُضمَّن الملفات داخل التطبيق.',
            url: 'mp3quran.net',
          ),
          const SizedBox(height: 6),
          Divider(color: gold.withValues(alpha: 0.2)),
          const SizedBox(height: 10),
          Text(
            'ملاحظة: لا يحتوي التطبيق على أي نص قرآني أو حديث أو ذكر من مصدر '
            'غير موثّق، وأي باب لم يُتحقق من مصدره لا يظهر.',
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    );
  }
}

String coverageText(Duration d) {
  if (d.inHours >= 24) {
    final days = d.inHours ~/ 24;
    final rest = d.inHours % 24;
    return rest == 0
        ? '${arNum(days)} يوم'
        : '${arNum(days)} يوم و${arNum(rest)} ساعة';
  }
  if (d.inMinutes >= 60) {
    final h = d.inMinutes ~/ 60;
    final m = d.inMinutes % 60;
    return m == 0 ? '${arNum(h)} ساعة' : '${arNum(h)} ساعة و${arNum(m)} دقيقة';
  }
  return '${arNum(d.inMinutes)} دقيقة';
}

/// نصوص الشريط العائم: أذكار قصيرة من نفس بيانات التطبيق.
List<String> overlayTexts() {
  final out = <String>[];
  for (final c in AppData.instance.adhkar) {
    for (final it in c.items) {
      final t = it.text.trim();
      if (t.length > 12 && t.length <= 120) out.add(t);
      if (out.length >= 40) return out;
    }
  }
  return out;
}

/// اختيار صوت الأذان مع زر سماع لكل تسجيل قبل ما يختاره.
class _AdhanPickerDialog extends StatefulWidget {
  const _AdhanPickerDialog();

  @override
  State<_AdhanPickerDialog> createState() => _AdhanPickerDialogState();
}

class _AdhanPickerDialogState extends State<_AdhanPickerDialog> {
  String? _playing;

  @override
  void dispose() {
    SystemBridge.stopPreview();
    super.dispose();
  }

  Future<void> _toggle(String file) async {
    if (_playing == file) {
      await SystemBridge.stopPreview();
      if (mounted) setState(() => _playing = null);
      return;
    }
    await SystemBridge.stopPreview();
    final ok = await SystemBridge.previewAdhan(file);
    if (!mounted) return;
    setState(() => _playing = ok ? file : null);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الملف الصوتي مش موجود في التطبيق')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return SimpleDialog(
      title: const Text('اختر صوت الأذان',
          style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
      children: [
        SizedBox(
          width: 330,
          height: 400,
          child: ListView.builder(
            itemCount: AppData.instance.adhan.length,
            itemBuilder: (_, i) {
              final a = AppData.instance.adhan[i];
              final playing = _playing == a.file;
              return InkWell(
                onTap: () => Navigator.pop(context, a),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name,
                          style: const TextStyle(
                              fontFamily: AppFonts.display, fontSize: 13)),
                      Text('${a.licence} · ${a.author}',
                          style: TextStyle(fontSize: 10, color: muted)),
                      const SizedBox(height: 2),
                      InkWell(
                        onTap: () => _toggle(a.file),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                  playing
                                      ? Icons.stop_circle
                                      : Icons.play_circle,
                                  color: gold,
                                  size: 18),
                              const SizedBox(width: 4),
                              Text(playing ? 'إيقاف' : 'استماع',
                                  style: TextStyle(
                                      fontFamily: AppFonts.display,
                                      fontSize: 11,
                                      color: gold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
