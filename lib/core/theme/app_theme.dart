import 'package:material_ui/material_ui.dart';

/// Colori comuni a tutti i temi (rialzi/ribassi e avvisi restano uguali per non confondere).
abstract final class AppColors {
  static const positive = Color(0xFF3DD68C);
  static const negative = Color(0xFFFF5C6C);
  static const warning = Color(0xFFF5B83D);
}

/// Temi dell'app, ispirati alle terre base. Il nome è la chiave salvata nelle preferenze.
enum AppPalette {
  notte(
    background: Color(0xFF0D0E12),
    surface: Color(0xFF16181F),
    surfaceHigh: Color(0xFF1D2029),
    border: Color(0xFF262934),
    text: Color(0xFFECEDF2),
    textMuted: Color(0xFF9A9FB0),
    accent: Color(0xFF8B7CFF),
    secondary: Color(0xFFF5C451),
  ),
  isola(
    background: Color(0xFF0A111C),
    surface: Color(0xFF111C2D),
    surfaceHigh: Color(0xFF172438),
    border: Color(0xFF1F2E45),
    text: Color(0xFFE6EEF8),
    textMuted: Color(0xFF8DA2BD),
    accent: Color(0xFF4A9BE8),
    secondary: Color(0xFF5FD3C6),
  ),
  palude(
    background: Color(0xFF0E0B12),
    surface: Color(0xFF19141F),
    surfaceHigh: Color(0xFF211A29),
    border: Color(0xFF2A2233),
    text: Color(0xFFECE6F2),
    textMuted: Color(0xFF9E93AD),
    accent: Color(0xFFB48CFF),
    secondary: Color(0xFF9BD16A),
  ),
  montagna(
    background: Color(0xFF120C0B),
    surface: Color(0xFF1D1412),
    surfaceHigh: Color(0xFF261A17),
    border: Color(0xFF33231F),
    text: Color(0xFFF5EAE6),
    textMuted: Color(0xFFB39A92),
    accent: Color(0xFFFF6A3D),
    secondary: Color(0xFFF5C451),
  ),
  foresta(
    background: Color(0xFF0A110D),
    surface: Color(0xFF121D16),
    surfaceHigh: Color(0xFF18261D),
    border: Color(0xFF213226),
    text: Color(0xFFE7F1EA),
    textMuted: Color(0xFF93AD9C),
    accent: Color(0xFF45B072),
    secondary: Color(0xFFE8B04A),
  ),
  pianura(
    brightness: Brightness.light,
    background: Color(0xFFF5F0E4),
    surface: Color(0xFFFFFCF5),
    surfaceHigh: Color(0xFFEDE5D3),
    border: Color(0xFFE2D7C0),
    text: Color(0xFF2A241A),
    textMuted: Color(0xFF7A6F5C),
    accent: Color(0xFFA8771F),
    secondary: Color(0xFF4A7FC1),
  );

  const AppPalette({
    this.brightness = Brightness.dark,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.secondary,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color secondary;

  static AppPalette parse(String? name) => values.where((p) => p.name == name).firstOrNull ?? notte;
}

/// Numeri tabulari per prezzi, punti vita e statistiche.
extension TabularFigures on TextStyle {
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

abstract final class AppTheme {
  static const _fontFamily = 'Inter';

  static ThemeData of(AppPalette p) => _build(
        brightness: p.brightness,
        background: p.background,
        surface: p.surface,
        surfaceHigh: p.surfaceHigh,
        border: p.border,
        text: p.text,
        textMuted: p.textMuted,
        accent: p.accent,
        secondary: p.secondary,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceHigh,
    required Color border,
    required Color text,
    required Color textMuted,
    required Color accent,
    required Color secondary,
  }) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: Colors.white,
      secondary: secondary,
      onSecondary: isDark ? Colors.black : Colors.white,
      error: AppColors.negative,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: textMuted,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHigh,
      outline: border,
      outlineVariant: border,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: border),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _fontFamily,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: text,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textMuted,
        subtitleTextStyle: TextStyle(fontFamily: _fontFamily, color: textMuted, fontSize: 13),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? background : surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accent.withValues(alpha: 0.18),
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? text : textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(color: states.contains(WidgetState.selected) ? accent : textMuted),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: border,
        linearMinHeight: 6,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide(color: border),
          selectedBackgroundColor: accent.withValues(alpha: 0.18),
          selectedForegroundColor: text,
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
