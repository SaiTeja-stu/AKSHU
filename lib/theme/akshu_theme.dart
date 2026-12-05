import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AkshuThemePreference { dark, light, system }

class AkshuThemeController extends ChangeNotifier {
  static final AkshuThemeController instance = AkshuThemeController._internal();
  factory AkshuThemeController() => instance;
  AkshuThemeController._internal();

  static const String _prefKey = 'akshu_theme_pref_v2';
  AkshuThemePreference _preference = AkshuThemePreference.dark;

  AkshuThemePreference get preference => _preference;

  bool get isDark {
    if (_preference == AkshuThemePreference.system) {
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      return brightness == Brightness.dark;
    }
    return _preference == AkshuThemePreference.dark;
  }

  ThemeMode get themeMode {
    switch (_preference) {
      case AkshuThemePreference.dark:
        return ThemeMode.dark;
      case AkshuThemePreference.light:
        return ThemeMode.light;
      case AkshuThemePreference.system:
        return ThemeMode.system;
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'light') {
      _preference = AkshuThemePreference.light;
    } else if (saved == 'system') {
      _preference = AkshuThemePreference.system;
    } else {
      _preference = AkshuThemePreference.dark;
    }
    notifyListeners();
  }

  Future<void> setPreference(AkshuThemePreference pref) async {
    _preference = pref;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, pref.name);
  }

  Future<void> toggle() async {
    await setPreference(isDark ? AkshuThemePreference.light : AkshuThemePreference.dark);
  }
}

/// Enterprise MNC design tokens (Obsidian Dark & Crisp Slate Light).
class AkshuColors {
  static bool get isDark => AkshuThemeController.instance.isDark;

  static Color get bg => isDark ? const Color(0xFF09090B) : const Color(0xFFF8FAFC);
  static Color get surface => isDark ? const Color(0xFF111114) : const Color(0xFFFFFFFF);
  static Color get surfaceAlt => isDark ? const Color(0xFF18181B) : const Color(0xFFF1F5F9);
  static Color get border => isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);

  static Color get textPrimary => isDark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);
  static Color get textSecondary => isDark ? const Color(0xFFA1A1AA) : const Color(0xFF475569);
  static Color get textMuted => isDark ? const Color(0xFF71717A) : const Color(0xFF64748B);

  static Color get shadowLight => Colors.transparent;
  static Color get shadowDark =>
      isDark ? Colors.black.withValues(alpha: 0.30) : Colors.black.withValues(alpha: 0.06);

  static const Color primary = Color(0xFF2563EB); // Enterprise Royal Blue
  static const Color secondary = Color(0xFF10B981); // Emerald
  static const Color warm = Color(0xFFEF4444); // Semantic Red
  static const Color gold = Color(0xFFF59E0B); // Semantic Amber

  static ThemeData buildTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final bgCol = dark ? const Color(0xFF09090B) : const Color(0xFFF8FAFC);
    final surfCol = dark ? const Color(0xFF111114) : const Color(0xFFFFFFFF);
    final txtCol = dark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);
    final mutedCol = dark ? const Color(0xFFA1A1AA) : const Color(0xFF475569);
    final borderCol = dark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bgCol,
      primaryColor: primary,
      colorScheme: dark
          ? ColorScheme.dark(
              primary: primary,
              secondary: secondary,
              surface: surfCol,
              onSurface: txtCol,
            )
          : ColorScheme.light(
              primary: primary,
              secondary: secondary,
              surface: surfCol,
              onSurface: txtCol,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: txtCol),
        titleTextStyle: TextStyle(
          color: txtCol,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfCol,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderCol),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfCol,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      dividerColor: borderCol,
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: txtCol),
        bodyMedium: TextStyle(color: txtCol),
        bodySmall: TextStyle(color: mutedCol),
      ),
    );
  }
}
