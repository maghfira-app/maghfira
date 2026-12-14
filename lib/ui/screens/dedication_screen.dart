import 'package:flutter/material.dart';

import '../theme.dart';

/// شاشة الإهداء: تظهر مرة واحدة أول ما التطبيق يتفتح.
class DedicationScreen extends StatelessWidget {
  const DedicationScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  static const String _intro = 'هذا العمل رحمة ونور على أرواحهم';

  static const List<String> _names = [
    'مصطفى السيد محمد حسن',
    'حسين السيد محمد حسن',
    'الحاجة نجاح',
  ];

  static const List<String> _duas = [
    'أسأل الله أن يكون هذا العمل منفعةً لهم في قبورهم، وأن يكون كل حرف وكل حسنة '
        'في ميزان حسناتهم جميعًا، وجميع موتى المسلمين أجمعين.',
    'اللهم اغفر لهم وارحمهم، وعافهم واعفُ عنهم، وأكرم نزلهم، ووسّع مدخلهم.',
    'وأن تدعو لهم بكثرة.',
  ];

  @override
  Widget build(BuildContext context) {
    const gold = AppColors.gold;
    const body = Color(0xFFF3EEE2);
    final h = MediaQuery.of(context).size.height;
    final photoH = h * 0.38;

    Widget line(String s,
        {double size = 12.5, Color color = body, double gap = 11}) {
      return Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: Text(
          s,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.naskh,
            fontFamilyFallback: const ['AmiriQuran', 'NotoSansArabic'],
            fontSize: size,
            height: 1.68,
            color: color,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: photoH,
            child: Image.asset(
              'assets/images/dedication.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: AppColors.darkBg),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Color(0x1A081A15),
                      Color(0x66081A15),
                      Color(0xFF081A15),
                      Color(0xFF081A15),
                    ],
                    stops: [
                      0.0,
                      photoH / h * 0.72,
                      photoH / h,
                      1.0,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: photoH * 0.92),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                    child: Column(
                      children: [
                        line('بسم الله الرحمن الرحيم',
                            size: 14, color: gold, gap: 12),
                        line(_intro, gap: 12),
                        for (final n in _names)
                          line(n, size: 16.5, color: gold, gap: 4),
                        const SizedBox(height: 8),
                        for (final s in _duas) line(s, gap: 10),
                        line('﴿إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ﴾',
                            size: 13.5, color: gold, gap: 2),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: AppColors.darkBg,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        'دخول التطبيق',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
