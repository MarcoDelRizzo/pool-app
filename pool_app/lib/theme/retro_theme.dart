import 'package:flutter/material.dart';

class RetroTheme {
  // Core palette - bowling alley / XP era vibes
  static const Color darkBg = Color(0xFF0A0A2E);
  static const Color deepTeal = Color(0xFF003333);
  static const Color teal = Color(0xFF006666);
  static const Color brightTeal = Color(0xFF00CCAA);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color gold = Color(0xFFFFCC00);
  static const Color cream = Color(0xFFFFF8DC);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color darkSilver = Color(0xFF808080);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // XP-style raised button colors
  static const Color buttonFace = Color(0xFFD4D0C8);
  static const Color buttonHighlight = Color(0xFFFFFFFF);
  static const Color buttonShadow = Color(0xFF808080);
  static const Color buttonDarkShadow = Color(0xFF404040);

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: darkBg,
      fontFamily: 'Courier',
      colorScheme: const ColorScheme.dark(
        primary: brightTeal,
        secondary: gold,
        surface: deepTeal,
      ),
    );
  }

  /// Classic XP/Win9x raised border decoration
  static BoxDecoration raisedBox({Color color = buttonFace}) {
    return BoxDecoration(
      color: color,
      border: const Border(
        top: BorderSide(color: buttonHighlight, width: 2),
        left: BorderSide(color: buttonHighlight, width: 2),
        right: BorderSide(color: buttonDarkShadow, width: 2),
        bottom: BorderSide(color: buttonDarkShadow, width: 2),
      ),
    );
  }

  /// Classic XP/Win9x sunken border decoration
  static BoxDecoration sunkenBox({Color color = deepTeal}) {
    return BoxDecoration(
      color: color,
      border: const Border(
        top: BorderSide(color: buttonDarkShadow, width: 2),
        left: BorderSide(color: buttonDarkShadow, width: 2),
        right: BorderSide(color: buttonHighlight, width: 2),
        bottom: BorderSide(color: buttonHighlight, width: 2),
      ),
    );
  }

  /// Glowing text style for headings
  static TextStyle glowText({
    double fontSize = 24,
    Color color = neonGreen,
  }) {
    return TextStyle(
      fontFamily: 'Courier',
      fontWeight: FontWeight.bold,
      fontSize: fontSize,
      color: color,
      shadows: [
        Shadow(color: color.withAlpha(180), blurRadius: 12),
        Shadow(color: color.withAlpha(100), blurRadius: 30),
      ],
    );
  }
}
