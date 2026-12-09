import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData]. Every colour, radius and spacing
/// value used by widgets comes from here.
abstract final class AppTheme {
  static const String _fontFamily = 'Inter';

  /// Bangla glyphs fall back to Noto Sans Bengali; both fonts are bundled so
  /// text renders correctly offline.
  static const List<String> _fontFallback = ['NotoSansBengali'];

  static const _spacing = AppSpacing();
  static const _radii = AppRadii();

  static ThemeData light() => _build(
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.cyan,
      onPrimary: AppPalette.white,
      primaryContainer: AppPalette.mist,
      onPrimaryContainer: AppPalette.ink,
      secondary: AppPalette.cyanStrong,
      onSecondary: AppPalette.white,
      error: AppPalette.coral,
      onError: AppPalette.white,
      errorContainer: AppPalette.lightErrorSoft,
      onErrorContainer: AppPalette.ink,
      surface: AppPalette.white,
      onSurface: AppPalette.ink,
      onSurfaceVariant: AppPalette.lightMuted,
      outline: AppPalette.lightOutline,
      outlineVariant: AppPalette.lightOutlineVariant,
      inverseSurface: AppPalette.ink,
      onInverseSurface: AppPalette.mist,
      inversePrimary: AppPalette.cyanLight,
      surfaceTint: Colors.transparent,
    ),
    colors: AppColors.light,
    background: AppPalette.lightBackground,
  );

  static ThemeData dark() => _build(
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.cyanLight,
      onPrimary: AppPalette.ink,
      primaryContainer: AppPalette.darkBrandSoft,
      onPrimaryContainer: AppPalette.mist,
      secondary: AppPalette.cyanLight,
      onSecondary: AppPalette.ink,
      error: AppPalette.coralLight,
      onError: AppPalette.ink,
      errorContainer: AppPalette.darkErrorSoft,
      onErrorContainer: AppPalette.mist,
      surface: AppPalette.ink,
      onSurface: AppPalette.mist,
      onSurfaceVariant: AppPalette.darkMuted,
      outline: AppPalette.darkOutline,
      outlineVariant: AppPalette.darkOutlineVariant,
      inverseSurface: AppPalette.mist,
      onInverseSurface: AppPalette.ink,
      inversePrimary: AppPalette.cyan,
      surfaceTint: Colors.transparent,
    ),
    colors: AppColors.dark,
    background: AppPalette.darkBackground,
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required AppColors colors,
    required Color background,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
    );
    final text = _textTheme(base.textTheme, scheme);
    final pill = RoundedRectangleBorder(borderRadius: _radii.pillAll);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [_spacing, _radii, colors],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: pill,
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.brandStrong
              : scheme.surface,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.brandStrong
                : scheme.outline,
          ),
        ),
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onBrandStrong
                : scheme.onSurface,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: _radii.mdAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.brandStrong,
          foregroundColor: colors.onBrandStrong,
          textStyle: text.labelLarge,
          shape: pill,
          padding: EdgeInsets.symmetric(
            horizontal: _spacing.xl,
            vertical: _spacing.md,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.brandStrong,
          textStyle: text.labelLarge,
          shape: pill,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.snackbarBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.snackbarForeground,
        ),
        actionTextColor: colors.snackbarAction,
        shape: RoundedRectangleBorder(borderRadius: _radii.mdAll),
        insetPadding: EdgeInsets.all(_spacing.lg),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(_radii.xl)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: _spacing.xl,
      ),
    );
  }

  /// Material 3 type scale with weights tuned for a scannable list, and a
  /// slightly taller line height so Bangla conjuncts don't collide.
  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    return base
        .copyWith(
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          bodyLarge: base.bodyLarge?.copyWith(height: 1.5),
          bodyMedium: base.bodyMedium?.copyWith(height: 1.45),
          bodySmall: base.bodySmall?.copyWith(height: 1.4),
          labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  }
}
