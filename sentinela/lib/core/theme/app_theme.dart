import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de tema do Sentinela (Material 3, claro e escuro), paleta
/// "espacial" (azul-noite) com acento laranja-fogo e ciano. Tipografia
/// Plus Jakarta Sans. Inspirado em Refactoring UI (hierarquia, profundidade).
class AppColors {
  AppColors._();
  static const primary = Color(0xFFFF6A3D); // laranja-fogo
  static const primary2 = Color(0xFFFFA24D);
  static const accent = Color(0xFF1AA9C4); // ciano (dados)
  static const safe = Color(0xFF2BD0A6); // verde (seguro)

  // Severidade (padrao)
  static const sevLow = Color(0xFFF4B400);
  static const sevMod = Color(0xFFFB8C00);
  static const sevHigh = Color(0xFFF4511E);
  static const sevCrit = Color(0xFFE5392E);

  // Severidade (modo daltonico - Okabe-Ito, seguro p/ daltonismo)
  static const cbLow = Color(0xFFF0E442); // amarelo
  static const cbMod = Color(0xFFE69F00); // laranja
  static const cbHigh = Color(0xFF0072B2); // azul
  static const cbCrit = Color(0xFFD55E00); // vermelho-laranja

  // Superficies escuras (navy)
  static const darkBg = Color(0xFF0A0F1C);
  static const darkSurf = Color(0xFF121A2B);
  static const darkSurf2 = Color(0xFF1A2336);

  // Superficies claras
  static const lightBg = Color(0xFFEEF2F9);
  static const lightSurf = Color(0xFFFFFFFF);
  static const lightSurf2 = Color(0xFFF4F7FC);
}

/// Tokens de espacamento, raio e duracao (escala fixa - Refactoring UI).
class Tokens {
  Tokens._();
  static const double s1 = 4, s2 = 8, s3 = 12, s4 = 16, s5 = 20, s6 = 24, s8 = 32;
  static const double rSm = 12, rMd = 16, rLg = 20, rXl = 26;
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration med = Duration(milliseconds: 280);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  // --- Compatibilidade (telas legadas, removidas ao fim da migracao v7) ---
  static const Color primary = AppColors.primary;
  static const Color secondary = AppColors.safe;
  static const Color bgDark = AppColors.darkBg;
  static const Color surfaceDark = AppColors.darkSurf;
  static const Color surfaceDark2 = AppColors.darkSurf2;

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: b,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: isDark ? AppColors.darkSurf : AppColors.lightSurf,
    );

    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseText);

    final scaffoldBg = isDark ? AppColors.darkBg : AppColors.lightBg;

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkSurf : AppColors.lightSurf,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.rLg),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : const Color(0x12101828),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurf : AppColors.lightSurf,
        indicatorColor: AppColors.primary.withValues(alpha: 0.16),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.all(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Tokens.rMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.darkSurf2 : AppColors.lightSurf2,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.rSm),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.rSm),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white10 : const Color(0x12101828),
        thickness: 1,
      ),
    );
  }
}
