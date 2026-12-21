import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/theme_service.dart';

/// Палитра приложения. Значения зависят от текущей темы ([ThemeService.isDark]),
/// поэтому это геттеры, а не константы.
class AppColors {
  static bool get _dark => ThemeService.instance.isDark;

  static Color get background => _dark ? const Color(0xFF0B0B0E) : const Color(0xFFF5F5F9);
  static Color get surface => _dark ? const Color(0xFF121217) : const Color(0xFFFFFFFF);
  static Color get card => _dark ? const Color(0xFF181820) : const Color(0xFFFFFFFF);
  static Color get cardElevated => _dark ? const Color(0xFF1F1F2A) : const Color(0xFFF0EFF6);
  static Color get cardBorder => _dark ? const Color(0xFF262634) : const Color(0xFFE4E3EC);

  static const Color primary = Color(0xFF9333EA);
  // Акцент для текста и иконок: на светлом фоне нужен более тёмный фиолетовый.
  static Color get primaryLight => _dark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF7C3AED);

  static Color get emerald => _dark ? const Color(0xFF10B981) : const Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF059669);

  static Color get textPrimary => _dark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
  static Color get textSecondary => _dark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);
  static Color get textMuted => _dark ? const Color(0xFF6B7280) : const Color(0xFF6B7280);

  static Color get chipBackground => _dark ? const Color(0xFF22222E) : const Color(0xFFF0EFF6);
  static Color get chipBorder => _dark ? const Color(0xFF2E2E3E) : const Color(0xFFE1DFEA);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF34D399), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  /// Тема для текущего режима; [AppColors] уже отдаёт нужную палитру.
  static ThemeData get current {
    final dark = ThemeService.instance.isDark;
    final base = dark ? ThemeData.dark() : ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: base.textTheme.copyWith(
        displayLarge: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.inter(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: AppColors.textPrimary),
        bodyMedium: GoogleFonts.inter(color: AppColors.textSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        headerBackgroundColor: AppColors.cardElevated,
        headerForegroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.cardBorder),
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          if (states.contains(WidgetState.disabled)) return AppColors.textMuted;
          return AppColors.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return null;
        }),
        todayForegroundColor: WidgetStatePropertyAll(AppColors.primaryLight),
        todayBorder: BorderSide(color: AppColors.primaryLight),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.cardBorder),
        ),
        hourMinuteColor: AppColors.card,
        hourMinuteTextColor: AppColors.textPrimary,
        dialBackgroundColor: AppColors.card,
        dialHandColor: AppColors.primary,
        dialTextColor: AppColors.textPrimary,
        entryModeIconColor: AppColors.primaryLight,
      ),
    );
  }
}
