import 'package:flutter/material.dart';

class HomePalette {
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color page(BuildContext context) =>
      _isDark(context) ? const Color(0xFF0F2238) : const Color(0xFFF9F3E4);

  static Color card(BuildContext context) =>
      _isDark(context) ? const Color(0xFF162D47) : const Color(0xFFFFFBF2);

  static Color cardBorder(BuildContext context) => _isDark(context)
      ? const Color(0xFFC9A24A).withValues(alpha: 0.35)
      : const Color(0xFFD9B866).withValues(alpha: 0.55);

  static BoxShadow cardShadow(BuildContext context) => _isDark(context)
      ? BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 16,
          offset: const Offset(0, 6),
        )
      : BoxShadow(
          color: const Color.fromRGBO(120, 90, 30, 0.10),
          blurRadius: 18,
          offset: const Offset(0, 8),
        );

  static Color track(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1B3350) : const Color(0xFFF1E7CE);

  static Color textMuted(BuildContext context) =>
      _isDark(context) ? const Color(0xFF9BA3AF) : const Color(0xFF5A6472);

  static Color gold = const Color(0xFFC9A24A);

  static Color goldDark = const Color(0xFF7A5C14);

  static Color navy(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF1ECDF) : const Color(0xFF1B3555);
}
