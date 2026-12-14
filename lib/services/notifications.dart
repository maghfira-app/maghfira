import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/models.dart';
import 'prayer_calc.dart';

/// التنبيهات: الصلوات، الصلاة على النبي، وتنبيه الانقطاع.
class Notifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const String _channelPrayer = 'prayer_times';
  static const String _channelReminder = 'reminders';
  // قناة منفصلة لتنبيه الصلاة على النبي لأن صوت القناة لا يتغيّر بعد إنشائها.
  static const String _channelSalawat = 'salawat_v2';
  static const String _channelPrePrayer = 'prayer_pre_v1';
  // ٢٠٠–٤٩٥ محجوزة لتنبيهات الصلاة (١٠٠ + اليوم×١٠ + الصلاة، و٢٠٠ لنفس الحاجة
  // للتنبيه اللي قبل الصلاة). الصلاة على النبي كانت بتبدأ من ٢٠٠، يعني كانت
  // بتمسح تنبيهات «قبل الصلاة». بقت في نطاق لوحدها.
  static const int _salawatBase = 5000;
  static const int _salawatCount = 480;

  /// أندرويد بيسمح بحوالي ٥٠٠ منبّه لكل تطبيق. بنحسب اللي الأذان واخده
  /// عشان الصلاة على النبي تاخد الباقي بس.
  static int _prayerAlarmCount = 0;
  static int _lastSalawatMinutes = 0;

  /// هل النظام بيسمح بتنبيهات دقيقة؟ على أندرويد 13/14 المانيفست لوحده مش كفاية.
  static bool _exactAllowed = true;
  static bool get exactAllowed => _exactAllowed;

  static Future<bool> refreshExactPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    try {
      final ok = await android?.canScheduleExactNotifications();
      _exactAllowed = ok ?? true;
    } catch (_) {
      _exactAllowed = true;
    }
    return _exactAllowed;
  }

  static AndroidScheduleMode get _mode => _exactAllowed
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// آخر خطأ حصل في الجدولة، عشان يبان في الإعدادات بدل ما يتبلع.
  static String? lastScheduleError;

  /// عدد التنبيهات المجدولة فعليًا عند النظام دلوقتي.
  static Future<int> pendingCount() async {
    try {
      final p = await _plugin.pendingNotificationRequests();
      return p.length;
    } catch (_) {
      return -1;
    }
  }

  /// يجدول أذان تجريبي بعد ١٠ ثواني بنفس القناة والصوت بالظبط.
  static Future<bool> testAdhan(String file) async {
    try {
      await refreshExactPermission();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(AndroidNotificationChannel(
        'adhan_${file}_v1',
        'صوت الأذان',
        description: 'صوت الأذان عند دخول وقت الصلاة',
        importance: Importance.high,
        sound: RawResourceAndroidNotificationSound(file),
        playSound: true,
      ));
      final at = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10));
      await _plugin.zonedSchedule(
        777,
        'تجربة الأذان',
        'الله أكبر، حي على الصلاة',
        at,
        _adhanDetails(file),
        androidScheduleMode: _mode,
      );
      lastScheduleError = null;
      return true;
    } catch (e) {
      lastScheduleError = '$e';
      return false;
    }
  }

  /// أقصى تغطية ممكنة للصلاة على النبي بالعدد الحالي من التنبيهات.
  static Duration salawatCoverage(int minutes) {
    const cap = 470;
    final room = (cap - _prayerAlarmCount).clamp(0, cap);
    final byRoom = Duration(minutes: minutes * room);
    final byCount = Duration(minutes: minutes * _salawatCount);
    const horizon = Duration(days: 7);
    final d = byRoom < byCount ? byRoom : byCount;
    return d < horizon ? d : horizon;
  }

  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // يبقى التوقيت المحلي كما هو لو تعذّر قراءته.
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    // إنشاء القنوات صراحةً قبل أي جدولة: صوت القناة يتثبت لحظة إنشائها.
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelSalawat,
      'الصلاة على النبي',
      description: 'تنبيه الصلاة على النبي ﷺ',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('salawat'),
      playSound: true,
    ));
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelPrePrayer,
      'تنبيه قبل الصلاة',
      description: 'تنبيه قبل دخول وقت الصلاة بخمس دقائق',
      importance: Importance.high,
    ));
    _ready = true;
  }

  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final ok = await android.requestNotificationsPermission();
      try {
        await android.requestExactAlarmsPermission();
      } catch (_) {
        // على الأندرويد الأقدم من 12 مفيش حاجة تتطلب.
      }
      return ok ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final ok = await ios.requestPermissions(alert: true, sound: true);
      return ok ?? false;
    }
    return true;
  }

  static NotificationDetails get _prayerDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelPrayer,
          'مواقيت الصلاة',
          channelDescription: 'تنبيه عند دخول وقت كل صلاة',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

  static NotificationDetails get _reminderDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelReminder,
          'تذكيرات',
          channelDescription: 'الصلاة على النبي وتذكيرات الاستخدام',
        ),
        iOS: DarwinNotificationDetails(),
      );

  static NotificationDetails _adhanDetails(String file) => NotificationDetails(
        android: AndroidNotificationDetails(
          'adhan_${file}_v1',
          'صوت الأذان',
          channelDescription: 'صوت الأذان عند دخول وقت الصلاة',
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound(file),
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(),
      );

  static NotificationDetails get _prePrayerDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelPrePrayer,
          'تنبيه قبل الصلاة',
          channelDescription: 'تنبيه قبل دخول وقت الصلاة بخمس دقائق',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(),
      );

  static NotificationDetails get _salawatDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelSalawat,
          'الصلاة على النبي',
          channelDescription: 'تنبيه الصلاة على النبي ﷺ',
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('salawat'),
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(),
      );

  static PrayerTimes? _lastTimes;
  static bool _lastPrePrayer = true;
  static String _lastAdhan = 'adhan_faisal_numan';

  /// يجدول تنبيهات الصلوات الخمس، وقبلها بخمس دقائق لو المفتاح مفتوح.
  ///
  /// ما بنستخدمش `cancelAll` عشان منمسحش تنبيه الصلاة على النبي المجدول.
  static Future<void> schedulePrayers(PrayerTimes times,
      {bool prePrayer = true,
      String adhanFile = 'adhan_faisal_numan',
      double? lat,
      double? lon,
      int days = 30}) async {
    _lastTimes = times;
    _lastPrePrayer = prePrayer;
    _lastAdhan = adhanFile;
    // قناة لكل تسجيل أذان، لأن صوت القناة بيتثبت لحظة إنشائها.
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await refreshExactPermission();
    await android?.createNotificationChannel(AndroidNotificationChannel(
      'adhan_${adhanFile}_v1',
      'صوت الأذان',
      description: 'صوت الأذان عند دخول وقت الصلاة',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound(adhanFile),
      playSound: true,
    ));
    final now = tz.TZDateTime.now(tz.local);
    lastScheduleError = null;
    // الأذان بيتجدول لأيام قدام، مش ليوم واحد بس، عشان يشتغل من غير ما يفتح
    // التطبيق كل يوم. الأرقام: ١٠٠ + (اليوم × ١٠) + ترتيب الصلاة.
    for (var d = 0; d < days; d++) {
      for (var i = 0; i < 6; i++) {
        await _plugin.cancel(100 + d * 10 + i);
        await _plugin.cancel(200 + d * 10 + i);
      }
    }
    for (var d = 0; d < days; d++) {
      PrayerTimes dayTimes;
      if (d == 0) {
        dayTimes = times;
      } else if (lat != null && lon != null) {
        dayTimes = const PrayerCalc().timesFor(
            date: DateTime.now().add(Duration(days: d)), lat: lat, lon: lon);
      } else {
        continue;
      }
      var idx = 0;
      for (final p in dayTimes.prayers) {
        final at = tz.TZDateTime.from(p.at, tz.local);
        final id = 100 + d * 10 + idx;
        if (at.isAfter(now)) {
          await _plugin.zonedSchedule(
            id,
            'حان وقت ${p.name}',
            'الله أكبر، حي على الصلاة',
            at,
            _adhanDetails(adhanFile),
            androidScheduleMode: _mode,
          );
        }
        final pre = at.subtract(const Duration(minutes: 5));
        if (prePrayer && pre.isAfter(now)) {
          await _plugin.zonedSchedule(
            200 + d * 10 + idx,
            'فاضل ٥ دقايق على ${p.name}',
            'استعد للصلاة',
            pre,
            _prePrayerDetails,
            androidScheduleMode: _mode,
          );
        }
        idx++;
      }
    }
    _prayerAlarmCount = days * 6 * (prePrayer ? 2 : 1);
    await _rebalanceSalawat();
  }

  /// بعد ما الأذان يتجدول، بنعيد حساب ميزانية الصلاة على النبي.
  static Future<void> _rebalanceSalawat() async {
    if (_lastSalawatMinutes > 0) await scheduleSalawat(_lastSalawatMinutes);
  }

  /// يعيد الجدولة بآخر مواقيت معروفة (بعد تغيير مفتاح التنبيه).
  static Future<void> reschedulePrayers(
      {String? adhanFile, double? lat, double? lon}) async {
    // لو مفيش مواقيت محفوظة في الذاكرة (بعد إعادة تشغيل التطبيق مثلًا)
    // بنحسبها على الجهاز، مش بنستنى شبكة ولا بنرجع من غير جدولة.
    final t = _lastTimes ??
        (lat != null && lon != null
            ? const PrayerCalc()
                .timesFor(date: DateTime.now(), lat: lat, lon: lon)
            : null);
    if (t == null) return;
    await schedulePrayers(t,
        prePrayer: _lastPrePrayer,
        adhanFile: adhanFile ?? _lastAdhan,
        lat: lat,
        lon: lon);
  }

  /// تنبيه الصلاة على النبي كل [minutes] دقيقة.
  ///
  /// أندرويد ما بيدعمش تكرار "كل N دقيقة" مباشرة، فبنجدول دفعة من التنبيهات
  /// الجاية (تغطي ٢٤ ساعة، بحد أقصى ٤٨ تنبيه)، وبنعيد تسليحها كل ما التطبيق
  /// يتفتح. بكده التنبيه بيفضل شغال والتطبيق مقفول.
  static Future<void> scheduleSalawat(int minutes) async {
    _lastSalawatMinutes = minutes;
    await cancelSalawat();
    if (minutes <= 0) return;
    await refreshExactPermission();
    final now = tz.TZDateTime.now(tz.local);
    final horizon = now.add(salawatCoverage(minutes));
    var at = now.add(Duration(minutes: minutes));
    var id = _salawatBase;
    while (at.isBefore(horizon) && id < _salawatBase + _salawatCount) {
      await _plugin.zonedSchedule(
        id++,
        'صلِّ على النبي ﷺ',
        'اللهم صلِّ وسلِّم على نبينا محمد',
        at,
        _salawatDetails,
        androidScheduleMode: _mode,
      );
      at = at.add(Duration(minutes: minutes));
    }
  }

  static Future<void> cancelSalawat() async {
    for (var i = 0; i < _salawatCount; i++) {
      await _plugin.cancel(_salawatBase + i);
    }
  }

  /// تنبيهات أذكار الصباح والمساء، وسورة الكهف يوم الجمعة.
  static Future<void> scheduleAdhkarReminders({
    required bool morning,
    required bool evening,
    required bool kahf,
  }) async {
    await _plugin.cancel(400);
    await _plugin.cancel(401);
    await _plugin.cancel(402);
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime nextAt(int hour, int minute) {
      var at =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      return at;
    }

    if (morning) {
      await _plugin.zonedSchedule(
        400, 'أذكار الصباح', 'ابدأ يومك بأذكار الصباح',
        nextAt(6, 30), _reminderDetails,
        androidScheduleMode: _mode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    if (evening) {
      await _plugin.zonedSchedule(
        401, 'أذكار المساء', 'وقت أذكار المساء',
        nextAt(18, 30), _reminderDetails,
        androidScheduleMode: _mode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    if (kahf) {
      var friday = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9, 0);
      while (friday.weekday != DateTime.friday || !friday.isAfter(now)) {
        friday = friday.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        402, 'سورة الكهف', 'الجمعة — وقت قراءة سورة الكهف',
        friday, _reminderDetails,
        androidScheduleMode: _mode,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// تنبيه لو لم يفتح المستخدم التطبيق لعدة أيام.
  static Future<void> scheduleInactivity(int days) async {
    await _plugin.cancel(300);
    if (days <= 0) return;
    await _plugin.zonedSchedule(
      300,
      'وحشتنا',
      'لسه فاضل وردك في المصحف، تعال نكمل سوا',
      tz.TZDateTime.now(tz.local).add(Duration(days: days)),
      _reminderDetails,
      androidScheduleMode: _mode,
    );
  }

  static Future<void> cancelPrayers() async {
    // نفس مدى الأرقام اللي schedulePrayers بيستخدمه (٣٠ يوم × ٦ صلوات).
    for (var d = 0; d < 30; d++) {
      for (var i = 0; i < 6; i++) {
        await _plugin.cancel(100 + d * 10 + i);
        await _plugin.cancel(200 + d * 10 + i);
      }
    }
  }

  static Future<void> cancelAll() => _plugin.cancelAll();
}
