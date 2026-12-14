import 'package:flutter/material.dart';

import '../../services/update_checker.dart';
import '../theme.dart';

/// شريط التحديث: بيقعد فوق شريط التنقل السفلي، وبيدفع المحتوى لفوق
/// فمش بيغطّي صف المواقيت ولا المصحف.
class UpdateBar extends StatelessWidget {
  const UpdateBar({super.key, required this.checker});

  final UpdateChecker checker;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: checker,
      builder: (context, _) {
        final info = checker.pending;
        if (info == null) return const SizedBox.shrink();
        return checker.asCard ? _card(context, info) : _bar(context, info);
      },
    );
  }

  static const _fallback = ['NotoSansArabic', 'AmiriQuran'];

  Widget _bar(BuildContext context, UpdateInfo info) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? AppColors.darkText : Colors.white;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.emerald,
        border: Border(
          top: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.arrow_circle_down_outlined,
              size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'فيه تحديث جديد',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontFamilyFallback: _fallback,
                fontSize: 12.5,
                color: text,
              ),
            ),
          ),
          _downloadButton(context, info, compact: true),
          _laterButton(context, text, compact: true),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, UpdateInfo info) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? AppColors.darkText : Colors.white;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.emerald,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.arrow_circle_down_outlined,
                  size: 24, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'فيه تحديث جديد',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontFamilyFallback: _fallback,
                        fontSize: 15,
                        color: text,
                      ),
                    ),
                    if (info.versionName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          'النسخة ${info.versionName}',
                          style: TextStyle(
                            fontFamily: AppFonts.ui,
                            fontFamilyFallback: _fallback,
                            fontSize: 11.5,
                            color: text.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _downloadButton(context, info, compact: false)),
              const SizedBox(width: 8),
              Expanded(child: _laterButton(context, text, compact: false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _downloadButton(BuildContext context, UpdateInfo info,
      {required bool compact}) {
    final onTap = () => checker.openDownloadPage();
    final label = Text(
      'نزّله',
      style: TextStyle(
        fontFamily: AppFonts.display,
        fontFamilyFallback: _fallback,
        fontSize: compact ? 12 : 13,
        color: AppColors.darkBg,
      ),
    );
    if (compact) {
      return TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.darkBg,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: label,
      );
    }
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBg,
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: label,
    );
  }

  Widget _laterButton(BuildContext context, Color text, {required bool compact}) {
    final label = Text(
      'بعدين',
      style: TextStyle(
        fontFamily: AppFonts.display,
        fontFamilyFallback: _fallback,
        fontSize: compact ? 12 : 13,
        color: text,
      ),
    );
    if (compact) {
      return TextButton(
        onPressed: () => checker.dismiss(),
        style: TextButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: label,
      );
    }
    return OutlinedButton(
      onPressed: () => checker.dismiss(),
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(0, 44),
        side: BorderSide(color: text.withValues(alpha: 0.4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: label,
    );
  }
}
