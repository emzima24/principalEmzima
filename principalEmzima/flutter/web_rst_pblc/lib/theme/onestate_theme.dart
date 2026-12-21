import 'package:material_ui/material_ui.dart';

class OnestatEcolors {
  static const bg = Color(0xFFF3F1FA);
  static const ink = Color(0xFF29264B);
  static const muted = Color(0xFF68647D);
  static const purple = Color(0xFF555393);
  static const yellow = Color(0xFFF5ED9D);
  static const line = Color(0xFFDEDBEA);
}

ThemeData buildAxiomaTheme() {
  return ThemeData(
    scaffoldBackgroundColor: OnestatEcolors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: OnestatEcolors.purple,
      surface: OnestatEcolors.bg,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 72,
        fontWeight: FontWeight.w700,
        letterSpacing: -2.5,
        color: OnestatEcolors.ink,
        height: 1.01,
      ),
      headlineMedium: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.6,
        color: OnestatEcolors.ink,
      ),
      bodyLarge: TextStyle(fontSize: 18, color: OnestatEcolors.muted, height: 1.55),
      bodyMedium: TextStyle(fontSize: 14, color: OnestatEcolors.ink),
    ),
  );
}