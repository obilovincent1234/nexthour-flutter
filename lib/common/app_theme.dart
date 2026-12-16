import 'package:flutter/material.dart';

/// NextHour 2026 visual system — deep navy surfaces + cyan accent
/// (matches the web theme: abyss-950 #040610, panel #0B1224, accent #22D3EE).
/// Used by buildDarkTheme()/buildLightTheme() in styles.dart via re-export
/// constants below; screens should prefer these tokens over ad-hoc colors.
class NX {
  // Brand
  static const Color accent = Color(0xFF22D3EE); // cyan-400
  static const Color accentDark = Color(0xFF0891B2); // cyan-600
  static const Color primary = Color(0xFF1D5FD9); // web primary blue
  static const Color gradientEnd = Color(0xFF6366F1); // indigo for hero gradients

  // Dark surfaces
  static const Color bgDark = Color(0xFF040610); // abyss-950
  static const Color panelDark = Color(0xFF0B1224);
  static const Color cardDark = Color(0xFF111A30);
  static const Color strokeDark = Color(0xFF1E2A45);
  static const Color textDark = Color(0xFFEEF2F7);
  static const Color mutedDark = Color(0xFF8A97AD);

  // Light surfaces
  static const Color bgLight = Color(0xFFF6F8FB);
  static const Color cardLight = Colors.white;
  static const Color strokeLight = Color(0xFFE3E9F2);
  static const Color textLight = Color(0xFF0F172A);
  static const Color mutedLight = Color(0xFF64748B);

  static const Color rating = Color(0xFFFBBF24); // amber-400
  static const Color live = Color(0xFFEF4444);

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color bg(BuildContext c) => isDark(c) ? bgDark : bgLight;
  static Color panel(BuildContext c) => isDark(c) ? panelDark : cardLight;
  static Color card(BuildContext c) => isDark(c) ? cardDark : cardLight;
  static Color stroke(BuildContext c) => isDark(c) ? strokeDark : strokeLight;
  static Color text(BuildContext c) => isDark(c) ? textDark : textLight;
  static Color muted(BuildContext c) => isDark(c) ? mutedDark : mutedLight;

  static const double radiusCard = 14;
  static const double radiusTile = 10;

  static LinearGradient heroGradient(BuildContext c) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          bg(c).withValues(alpha: 0.15),
          Colors.transparent,
          bg(c).withValues(alpha: 0.55),
          bg(c),
        ],
        stops: const [0.0, 0.35, 0.72, 1.0],
      );

  static BoxShadow softShadow(BuildContext c) => BoxShadow(
        color: Colors.black.withValues(alpha: isDark(c) ? 0.35 : 0.08),
        blurRadius: 14,
        offset: const Offset(0, 6),
      );
}
