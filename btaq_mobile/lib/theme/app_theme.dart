import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const Color bgDeep = Color(0xFF0A192F);
  static const Color bg = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceHigh = Color(0xFFE2E8F0);
  static const Color border = Color(0xFFCBD5E1);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0x26D4AF37);
  static const Color textPrimary = Color(0xFF0A192F);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color gain = Color(0xFF16A34A);
  static const Color gainDeep = Color(0xFF15803D);
  static const Color loss = Color(0xFFDC2626);
  static const Color danger = Color(0xFFEF4444);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF0284C7);
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4; static const double sm = 8; static const double md = 12;
  static const double lg = 16; static const double xl = 24; static const double xxl = 32;
}

class AppRadius {
  AppRadius._();
  static const double sm = 8; static const double md = 12; static const double lg = 16;
}
class AppText {
  AppText._();
  static const TextStyle h1 = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, color: AppColors.textPrimary);
  static const TextStyle h2 = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3, color: AppColors.textPrimary);
  static const TextStyle h3 = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: AppColors.textPrimary);
  static const TextStyle body = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45, color: AppColors.textPrimary);
  static const TextStyle bodyStrong = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.45, color: AppColors.textPrimary);
  static const TextStyle caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4, color: AppColors.textSecondary);
  static const TextStyle button = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2);
  static const TextStyle figure = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontFeatures: [FontFeature.tabularFigures()]);
  static const TextStyle figureLarge = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFeatures: [FontFeature.tabularFigures()]);
}

class AppTheme {
  AppTheme._();
  static ThemeData get dark {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));
    OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: c, width: w));
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.gold, onPrimary: AppColors.bgDeep,
        secondary: AppColors.gold, onSecondary: AppColors.bgDeep,
        surface: AppColors.surface, onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceHigh, outline: AppColors.border,
        error: AppColors.danger, onError: Colors.white,
      ),
      textTheme: const TextTheme(
        headlineMedium: AppText.h1, titleLarge: AppText.h2, titleMedium: AppText.h3,
        bodyLarge: AppText.body, bodyMedium: AppText.body, bodySmall: AppText.caption,
        labelLarge: AppText.button, labelMedium: AppText.caption, labelSmall: AppText.caption,
      ),
      appBarTheme: const AppBarTheme(
        toolbarHeight: 46, backgroundColor: AppColors.bgDeep, foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: AppColors.gold, size: 20),
        elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
        titleTextStyle: TextStyle(color: AppColors.gold, fontSize: 14.5, fontWeight: FontWeight.bold),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface, elevation: 0, margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md), side: const BorderSide(color: Color(0x4DD4AF37), width: 0.8)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold, foregroundColor: AppColors.bgDeep,
          disabledBackgroundColor: AppColors.surfaceHigh, disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(0, 48), elevation: 0, shape: shape, textStyle: AppText.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold, minimumSize: const Size(0, 48),
          side: const BorderSide(color: AppColors.gold), shape: shape, textStyle: AppText.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.gold, textStyle: AppText.button),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        labelStyle: AppText.body.copyWith(color: AppColors.textSecondary),
        border: field(AppColors.border), enabledBorder: field(AppColors.border),
        focusedBorder: field(AppColors.gold, 1.5), errorBorder: field(AppColors.danger), focusedErrorBorder: field(AppColors.danger, 1.5),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.bgDeep, indicatorColor: AppColors.goldSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => AppText.caption.copyWith(
              color: s.contains(WidgetState.selected) ? AppColors.gold : const Color(0xFF94A3B8))),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? AppColors.gold : const Color(0xFF94A3B8))),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceHigh, selectedColor: AppColors.goldSoft,
        labelStyle: AppText.caption.copyWith(color: AppColors.textPrimary),
        side: const BorderSide(color: Color(0x4DD4AF37), width: 0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface, titleTextStyle: AppText.h2, contentTextStyle: AppText.body,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHigh, contentTextStyle: AppText.body,
        behavior: SnackBarBehavior.floating, shape: shape,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.gold),
    );
  }
}


