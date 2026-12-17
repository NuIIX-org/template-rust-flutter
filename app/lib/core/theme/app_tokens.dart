import 'package:flutter/material.dart';

/// Semantic design tokens enforcing WCAG 2.1 AA contrast, spacing, and motion rules.
@immutable
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  /// Creates a token set for light or dark themes.
  const AppDesignTokens({
    required this.canvasBg,
    required this.surfaceBg,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// Light palette meeting >= 4.5:1 text contrast.
  static const AppDesignTokens light = AppDesignTokens(
    canvasBg: Color(0xFFF6F7FB),
    surfaceBg: Color(0xFFFFFFFF),
    borderSubtle: Color(0xFFD6DAE4),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF4B5563),
    accent: Color(0xFF2563EB),
    success: Color(0xFF047857),
    warning: Color(0xFFB45309),
    danger: Color(0xFFB91C1C),
  );

  /// Dark palette meeting >= 4.5:1 text contrast.
  static const AppDesignTokens dark = AppDesignTokens(
    canvasBg: Color(0xFF0D1117),
    surfaceBg: Color(0xFF161B22),
    borderSubtle: Color(0xFF30363D),
    textPrimary: Color(0xFFF0F6FC),
    textSecondary: Color(0xFF9EA7B3),
    accent: Color(0xFF58A6FF),
    success: Color(0xFF3FB950),
    warning: Color(0xFFD29922),
    danger: Color(0xFFF85149),
  );

  /// Background canvas color.
  final Color canvasBg;

  /// Elevated card surface color.
  final Color surfaceBg;

  /// Subtle 1px divider/border color.
  final Color borderSubtle;

  /// Primary text color.
  final Color textPrimary;

  /// Muted metadata text color.
  final Color textSecondary;

  /// Primary action accent color.
  final Color accent;

  /// Positive status color.
  final Color success;

  /// Warning status color.
  final Color warning;

  /// Error status color.
  final Color danger;

  /// Responsive breakpoint threshold separating compact mobile from medium tablet/web layouts.
  static const double compactBreakpoint = 600;

  /// Responsive breakpoint threshold separating medium layouts from expanded desktop layouts.
  static const double expandedBreakpoint = 1024;

  /// Minimum interactive hit-target size for mobile touch ergonomics.
  static const double minTouchTarget = 48;

  /// Standard grid spacing unit.
  static const double spaceMd = 16;

  /// Large grid spacing unit.
  static const double spaceLg = 24;

  /// Respects OS reduced-motion accessibility settings.
  static Duration motionDuration(BuildContext context, Duration base) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;

  /// Reads [AppDesignTokens] from the nearest [Theme], falling back to [light].
  static AppDesignTokens of(BuildContext context) =>
      Theme.of(context).extension<AppDesignTokens>() ?? light;

  @override
  AppDesignTokens copyWith({
    Color? canvasBg,
    Color? surfaceBg,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? success,
    Color? warning,
    Color? danger,
  }) =>
      AppDesignTokens(
        canvasBg: canvasBg ?? this.canvasBg,
        surfaceBg: surfaceBg ?? this.surfaceBg,
        borderSubtle: borderSubtle ?? this.borderSubtle,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        accent: accent ?? this.accent,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        danger: danger ?? this.danger,
      );

  @override
  AppDesignTokens lerp(ThemeExtension<AppDesignTokens>? other, double t) {
    if (other is! AppDesignTokens) {
      return this;
    }
    return AppDesignTokens(
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t) ?? canvasBg,
      surfaceBg: Color.lerp(surfaceBg, other.surfaceBg, t) ?? surfaceBg,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
    );
  }
}

/// Builds light and dark [ThemeData] configured with [AppDesignTokens].
ThemeData buildAppTheme(Brightness brightness) {
  final AppDesignTokens tokens = brightness == Brightness.dark
      ? AppDesignTokens.dark
      : AppDesignTokens.light;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: tokens.canvasBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: tokens.accent,
      brightness: brightness,
    ),
    extensions: <ThemeExtension<dynamic>>[tokens],
  );
}
