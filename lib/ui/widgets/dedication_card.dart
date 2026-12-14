import 'package:flutter/material.dart';

import '../../data/settings.dart';
import '../theme.dart';
import '../screens/dedication_screen.dart';

/// بطاقة الإهداء: تظهر مرة واحدة أول ما التطبيق يتفتح.
class DedicationCard extends StatelessWidget {
  const DedicationCard({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.gold(context);
    final muted = AppTheme.muted(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withValues(alpha: 0.45), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'صدقة جارية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: gold,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 14),
            _Line(
              'هذا العمل رحمة ونور على أرواحهم',
              color: onSurface,
              size: 14.5,
            ),
            const SizedBox(height: 8),
            for (final n in const [
              'مصطفى السيد محمد حسن',
              'حسين السيد محمد حسن',
              'الحاجة نجاح',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  n,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.naskh,
                    fontSize: 18,
                    height: 1.6,
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            _Line(
              'أسأل الله أن يكون هذا العمل منفعةً لهم في قبورهم، وأن يكون كل حرف وكل حسنة في ميزان حسناتهم جميعًا، وجميع موتى المسلمين أجمعين.',
              color: onSurface,
              size: 14.5,
            ),
            const SizedBox(height: 14),
            _Line(
              'اللهم اغفر لهم وارحمهم، وعافهم واعفُ عنهم، وأكرم نزلهم، ووسّع مدخلهم.',
              color: onSurface,
              size: 14.5,
            ),
            const SizedBox(height: 14),
            _Line(
              'وأن تدعو لهم بكثرة.',
              color: onSurface,
              size: 14.5,
            ),
            const SizedBox(height: 14),
            Text(
              'صاحب التطبيق: طارق محمد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.ui,
                fontSize: 12.5,
                color: muted,
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: gold.withValues(alpha: 0.22), height: 1),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onClose,
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: const Color(0xFF10231C),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('تم'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'تُعرض مرة واحدة فقط',
              style: TextStyle(fontSize: 10.5, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {required this.color, required this.size});

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppFonts.naskh,
        fontSize: size,
        height: 1.9,
        color: color,
      ),
    );
  }
}

/// شاشة الإهداء مبنية وجاهزة، ومقفولة لحد ما صاحب التطبيق يعتمد نصها.
const bool kDedicationEnabled = true;

/// يعرض شاشة الإهداء كاملة أول ما التطبيق يتفتح، مرة واحدة بس.
Future<void> showDedicationDialog(BuildContext context, Settings settings) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (ctx, _, __) => DedicationScreen(
        onContinue: () async {
          await settings.setDedicationSeen();
          if (ctx.mounted) Navigator.of(ctx).pop();
        },
      ),
    ),
  );
}
