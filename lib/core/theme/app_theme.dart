// Dark, high-contrast theme suited to dense market data.
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color up = Color(0xFF1DB975);
  static const Color down = Color(0xFFEF5350);
  static const Color neutral = Color(0xFF9E9E9E);

  /// Green for gain, red for loss, grey for zero.
  static Color forSign(int signum) =>
      signum > 0 ? up : (signum < 0 ? down : neutral);
}

abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF5B7CFA),
        appBarTheme: const AppBarTheme(centerTitle: false),
        dividerTheme: const DividerThemeData(space: 1, thickness: 0.5),
      );
}
