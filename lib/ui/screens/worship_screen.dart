import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../theme.dart';

/// متابعة العبادة اليومية: الصلوات الخمس، ورد القرآن، والصيام.
class WorshipScreen extends StatelessWidget {
  const WorshipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final today = DateTime.now();
    final done = s.worshipDone(today);
    final (hd, _, _) = tabularHijri(today);
    final isWhiteDay = hd == 13 || hd == 14 || hd == 15;
    final isMonThu = today.weekday == DateTime.monday ||
        today.weekday == DateTime.thursday;

    Widget row(String key, String title, {String? hint}) {
      final on = done.contains(key);
      return SwitchListTile(
        value: on,
        activeThumbColor: gold,
        title: Text(title,
            style: TextStyle(fontFamily: AppFonts.display, fontSize: 13)),
        subtitle: hint == null
            ? null
            : Text(hint,
                style: TextStyle(fontSize: 10.5, color: muted)),
        onChanged: (v) => s.toggleWorship(today, key, v),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('متابعة العبادة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 4),
            child: Text('اليوم ${arNum(today.day)}/${arNum(today.month)}',
                style: TextStyle(
                    fontFamily: AppFonts.display, fontSize: 11, color: muted)),
          ),
          Card(
            child: Column(
              children: [
                row('fajr', 'صلاة الفجر'),
                row('dhuhr', 'صلاة الظهر'),
                row('asr', 'صلاة العصر'),
                row('maghrib', 'صلاة المغرب'),
                row('isha', 'صلاة العشاء'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                row('wird', 'ورد القرآن',
                    hint: 'اقرأ وردك من تبويب الختمة'),
                row('fasting', 'صيام اليوم',
                    hint: isWhiteDay
                        ? 'النهاردة من الأيام البيض (${arNum(hd)})'
                        : isMonThu
                            ? 'النهاردة من صيام الاثنين والخميس'
                            : 'الأيام البيض: ١٣ و١٤ و١٥ هجري'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'البيانات محفوظة على جهازك فقط لكل يوم، وبتتصفّر لوحدها مع بداية '
            'يوم جديد.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: muted),
          ),
        ],
      ),
    );
  }
}
