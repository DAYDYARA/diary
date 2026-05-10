import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _theme = _buildLightTheme();

  ThemeData get theme => _theme;

  void setLight() {
    _theme = _buildLightTheme();
    notifyListeners();
  }

  void setDark() {
    _theme = _buildDarkTheme();
    notifyListeners();
  }

  void setCute() {
    _theme = _buildCuteTheme();
    notifyListeners();
  }
}

ThemeData _buildLightTheme() {
  return _buildTheme(
    seedColor: const Color(0xFFB5893B),
    scaffoldColor: const Color(0xFFF7EFD8),
    surfaceColor: const Color(0xFFFFFBF3),
    inputFillColor: const Color(0xFFFDF6E7),
    brightness: Brightness.light,
  );
}

ThemeData _buildDarkTheme() {
  return _buildTheme(
    seedColor: const Color(0xFF58C7E8),
    scaffoldColor: const Color(0xFF10232C),
    surfaceColor: const Color(0xFF173540),
    inputFillColor: const Color(0xFF17313B),
    brightness: Brightness.dark,
  );
}

ThemeData _buildCuteTheme() {
  return _buildTheme(
    seedColor: const Color(0xFFE57A9D),
    scaffoldColor: const Color(0xFFFFEEF3),
    surfaceColor: const Color(0xFFFFF8FB),
    inputFillColor: const Color(0xFFFFF4F8),
    brightness: Brightness.light,
  );
}

ThemeData _buildTheme({
  required Color seedColor,
  required Color scaffoldColor,
  required Color surfaceColor,
  required Color inputFillColor,
  required Brightness brightness,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  final baseTheme = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
  );
  final textColor =
      brightness == Brightness.dark ? const Color(0xFFF3F7F9) : const Color(0xFF2E2516);

  return baseTheme.copyWith(
    scaffoldBackgroundColor: scaffoldColor,
    canvasColor: scaffoldColor,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: textColor,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: baseTheme.textTheme.titleLarge?.copyWith(
        color: textColor,
        fontWeight: FontWeight.w700,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    ),
    cardTheme: CardThemeData(
      color: surfaceColor,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    dividerColor: scheme.outline.withOpacity(0.28),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: seedColor,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    iconTheme: IconThemeData(color: textColor),
    textTheme: baseTheme.textTheme.apply(
      bodyColor: textColor,
      displayColor: textColor,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputFillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: scheme.outline.withOpacity(0.28)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: scheme.outline.withOpacity(0.28)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: seedColor,
          width: 1.5,
        ),
      ),
      labelStyle: TextStyle(color: textColor.withOpacity(0.72)),
      hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}
