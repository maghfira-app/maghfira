import 'package:flutter/material.dart';

/// ألوان الهوية: أخضر داكن وذهبي وأبيض كريمي.
class AppColors {
  static const darkBg = Color(0xFF081A15);
  static const darkCard = Color(0xFF0F2A22);
  static const darkCardAlt = Color(0xFF123128);
  static const gold = Color(0xFFD9BC72);
  static const goldDeep = Color(0xFFB9964A);
  static const emerald = Color(0xFF0F5B45);
  static const darkText = Color(0xFFF4F0E4);
  static const darkMuted = Color(0xFF93A8A0);

  static const lightBg = Color(0xFFF7F3E8);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightCardAlt = Color(0xFFFDFBF4);
  static const goldLight = Color(0xFF8E6C1B);
  static const lightText = Color(0xFF0E241D);
  static const lightMuted = Color(0xFF5C7268);
}

class AppFonts {
  static const ui = 'NotoSansArabic';
  static const display = 'NotoKufiArabic';
  static const quran = 'AmiriQuran';
  static const naskh = 'NotoNaskhArabic';
}

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.gold,
        secondary: AppColors.goldDeep,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
      ),
      textTheme: _text(base.textTheme, AppColors.darkText),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 18,
          color: AppColors.darkText,
        ),
        iconTheme: IconThemeData(color: AppColors.darkText),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.18)),
        ),
      ),
      dividerColor: AppColors.gold.withValues(alpha: 0.18),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        indicatorColor: AppColors.gold.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 10,
          color: AppColors.darkMuted,
        )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 22,
              color: states.contains(WidgetState.selected)
                  ? AppColors.gold
                  : AppColors.darkMuted,
            )),
      ),
    );
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.goldLight,
        secondary: AppColors.goldDeep,
        surface: AppColors.lightCard,
        onSurface: AppColors.lightText,
      ),
      textTheme: _text(base.textTheme, AppColors.lightText),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 18,
          color: AppColors.lightText,
        ),
        iconTheme: IconThemeData(color: AppColors.lightText),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.lightText.withValues(alpha: 0.08)),
        ),
      ),
      dividerColor: AppColors.lightText.withValues(alpha: 0.10),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightCard,
        indicatorColor: AppColors.goldLight.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 10,
          color: AppColors.lightMuted,
        )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 22,
              color: states.contains(WidgetState.selected)
                  ? AppColors.goldLight
                  : AppColors.lightMuted,
            )),
      ),
    );
  }

  static TextTheme _text(TextTheme base, Color color) =>
      base.apply(bodyColor: color, displayColor: color).copyWith(
            bodyMedium: base.bodyMedium?.copyWith(fontFamily: AppFonts.ui),
            bodySmall: base.bodySmall?.copyWith(fontFamily: AppFonts.ui),
            titleMedium: base.titleMedium?.copyWith(fontFamily: AppFonts.display),
            titleLarge: base.titleLarge?.copyWith(fontFamily: AppFonts.display),
          );

  static Color gold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.gold
          : AppColors.goldLight;

  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkMuted
          : AppColors.lightMuted;
}
