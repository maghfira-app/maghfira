import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/arabic.dart';
import '../../core/khatma_logic.dart';
import '../../data/app_data.dart';
import '../theme.dart';
import 'quran_reader_screen.dart';

class KhatmaScreen extends StatelessWidget {
  const KhatmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final now = DateTime.now();
    final plan = settings.khatma;

    if (plan == null) {
      return _StartPlan(onStart: (days) => settings.startKhatma(days));
    }

    final day = plan.dayPlan(plan.currentDay(now));
    final firstPage = AppData.instance.pageOf(day.fromPage);
    final lastPage = AppData.instance.pageOf(day.toPage);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text('ختمة القرآن',
            style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        Text(
          'خطة ${arNum(plan.totalDays)} يومًا · بدأت ${arNum(plan.startDate.day)}/${arNum(plan.startDate.month)}',
          style: TextStyle(fontSize: 11.5, color: muted),
        ),
        const SizedBox(height: 18),
        Center(child: _Ring(plan: plan, now: now)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
                child: _Stat(
                    label: 'ورد اليوم',
                    value: arNum(day.pages),
                    unit: 'صفحة')),
            const SizedBox(width: 12),
            Expanded(
                child: _Stat(
                    label: 'أيام متتالية',
                    value: arNum(plan.daysDone),
                    unit: 'يوم')),
            const SizedBox(width: 12),
            Expanded(
                child: _Stat(
                    label: 'آخر ورد',
                    value: arNum(plan.pagesRead),
                    unit: 'صفحة')),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ورد النهاردة',
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                          'صفحة ${arNum(day.fromPage)}–${arNum(day.toPage)}',
                          style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 10.5,
                              color: gold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'من ${AppData.instance.surah(firstPage.fromSurah).short} آية ${arNum(firstPage.fromAyah)}',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                const SizedBox(height: 3),
                Text(
                  'لحد ${AppData.instance.surah(lastPage.toSurah).short} آية ${arNum(lastPage.toAyah)}',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: plan.progress,
                    minHeight: 6,
                    backgroundColor: gold.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(gold),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: const Color(0xFF0B241C),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuranReaderScreen(
                          surahId: firstPage.fromSurah,
                          initialAyah: firstPage.fromAyah,
                        ),
                      ),
                    ),
                    child: Text('ابدأ ورد النهاردة',
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => settings.setKhatmaPages(
                            plan.pagesRead + day.pages),
                        child: Text('خلّصت ورد النهاردة',
                            style: TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 11.5,
                                color: gold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'إلغاء الختمة',
                      onPressed: () => settings.cancelKhatma(),
                      icon: Icon(Icons.delete_outline, color: muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('أجزاء الختمة · ${arNum(plan.daysDone)} من ${arNum(plan.totalDays)}',
            style: TextStyle(
                fontFamily: AppFonts.display, fontSize: 11, color: muted)),
        const SizedBox(height: 8),
        _DaysGrid(plan: plan, now: now),
      ],
    );
  }
}

class _DaysGrid extends StatelessWidget {
  const _DaysGrid({required this.plan, required this.now});
  final KhatmaPlan plan;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final today = plan.currentDay(now);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 10,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 1.5,
      ),
      itemCount: plan.totalDays,
      itemBuilder: (context, i) {
        final done = i + 1 < today;
        final current = i + 1 == today;
        return Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? gold.withValues(alpha: 0.10) : null,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
                color: current
                    ? gold
                    : done
                        ? Colors.transparent
                        : gold.withValues(alpha: 0.18)),
          ),
          child: Text(arNum(i + 1),
              style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 9,
                  color: done || current ? gold : muted)),
        );
      },
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.plan, required this.now});
  final KhatmaPlan plan;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return SizedBox(
      width: 176,
      height: 176,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 176,
            height: 176,
            child: CircularProgressIndicator(
              value: plan.progress,
              strokeWidth: 9,
              backgroundColor: gold.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(gold),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(arNum(plan.daysDone),
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: gold,
                      height: 1)),
              Text('يوم مكتمل من ${arNum(plan.totalDays)}',
                  style: TextStyle(
                      fontFamily: AppFonts.display, fontSize: 11, color: muted)),
              Text('متبقي ${arNum(plan.daysLeft)} يوم',
                  style: TextStyle(fontSize: 10, color: muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.unit});
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontFamily: AppFonts.display, fontSize: 10, color: muted)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value,
                    style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(fontSize: 10, color: muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StartPlan extends StatefulWidget {
  const _StartPlan({required this.onStart});
  final ValueChanged<int> onStart;

  @override
  State<_StartPlan> createState() => _StartPlanState();
}

class _StartPlanState extends State<_StartPlan> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
      children: [
        Text('ختمة القرآن',
            style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text('حدّد في كام يوم تحب تختم، والتطبيق يقسّم لك الورد يوميًا.',
            style: TextStyle(fontSize: 12, color: muted)),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              Text(arNum(_days),
                  style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 56,
                      fontWeight: FontWeight.w700,
                      color: gold,
                      height: 1)),
              Text('يوم', style: TextStyle(fontSize: 12, color: muted)),
              const SizedBox(height: 6),
              Text(
                'حوالي ${arNum((604 / _days).ceil())} صفحة في اليوم',
                style: TextStyle(fontSize: 11.5, color: muted),
              ),
            ],
          ),
        ),
        Slider(
          value: _days.toDouble(),
          min: 7,
          max: 90,
          divisions: 83,
          activeColor: gold,
          label: arNum(_days),
          onChanged: (v) => setState(() => _days = v.round()),
        ),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [7, 15, 30, 60, 90]
              .map((d) => ChoiceChip(
                    label: Text('${arNum(d)} يوم',
                        style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontSize: 11,
                            color: _days == d ? const Color(0xFF0B241C) : gold)),
                    selected: _days == d,
                    selectedColor: gold,
                    backgroundColor: gold.withValues(alpha: 0.08),
                    onSelected: (_) => setState(() => _days = d),
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: const Color(0xFF0B241C),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () => widget.onStart(_days),
          child: Text('ابدأ الختمة',
              style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
