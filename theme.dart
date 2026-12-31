import 'package:flutter/material.dart';

class InroutineColors {
  static const Color darkCanvas = Color(0xFF080D18);
  static const Color darkSurface = Color(0xFF0F1729);
  static const Color darkElevated = Color(0xFF151F36);
  static const Color darkBorder = Color(0x1F94A3B8);

  static const Color lightCanvas = Color(0xFFF5F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEEF2F8);
  static const Color lightBorder = Color(0x140F172A);

  static const Color blue = Color(0xFF3B82F6);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color teal = Color(0xFF14B8A6);
  static const Color rose = Color(0xFFF43F5E);
  static const Color indigo = Color(0xFF6366F1);

  static Color fromKey(String key) {
    switch (key) {
      case 'violet':
        return violet;
      case 'indigo':
        return indigo;
      case 'teal':
        return teal;
      case 'amber':
        return amber;
      case 'rose':
        return rose;
      case 'emerald':
        return emerald;
      case 'slate':
        return const Color(0xFF64748B);
      default:
        return blue;
    }
  }
}

class InroutineTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: InroutineColors.blue,
      brightness: Brightness.dark,
      surface: InroutineColors.darkSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: InroutineColors.darkCanvas,
      dividerColor: InroutineColors.darkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: InroutineColors.darkCanvas,
        foregroundColor: Color(0xFFF1F5F9),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF0B1120),
        indicatorColor: Color(0x333B82F6),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Color(0xFF0B1120),
        indicatorColor: Color(0x333B82F6),
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: InroutineColors.blue,
      brightness: Brightness.light,
      surface: InroutineColors.lightSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: InroutineColors.lightCanvas,
      dividerColor: InroutineColors.lightBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: InroutineColors.lightCanvas,
        foregroundColor: Color(0xFF0D1526),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0x223B82F6),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0x223B82F6),
      ),
    );
  }
}

BoxDecoration inroutineCardDecoration(BuildContext context, {double radius = 18}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: isDark ? InroutineColors.darkSurface : InroutineColors.lightSurface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: isDark ? InroutineColors.darkBorder : InroutineColors.lightBorder,
    ),
  );
}
