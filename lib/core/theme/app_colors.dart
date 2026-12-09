import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Semantic colours that [ColorScheme] has no slot for, read with
/// `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brandStrong,
    required this.onBrandStrong,
    required this.muted,
    required this.readSurface,
    required this.errorSoft,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.snackbarAction,
    required this.cardShadow,
  });

  static const light = AppColors(
    brandStrong: AppPalette.cyanStrong,
    onBrandStrong: AppPalette.white,
    muted: AppPalette.lightMuted,
    readSurface: AppPalette.lightReadSurface,
    errorSoft: AppPalette.lightErrorSoft,
    skeleton: AppPalette.lightSkeleton,
    skeletonHighlight: AppPalette.lightSkeletonHighlight,
    snackbarBackground: AppPalette.ink,
    snackbarForeground: AppPalette.mist,
    snackbarAction: AppPalette.amber,
    cardShadow: Color(0x140F2530),
  );

  static const dark = AppColors(
    brandStrong: AppPalette.cyanLight,
    onBrandStrong: AppPalette.ink,
    muted: AppPalette.darkMuted,
    readSurface: AppPalette.darkReadSurface,
    errorSoft: AppPalette.darkErrorSoft,
    skeleton: AppPalette.darkSkeleton,
    skeletonHighlight: AppPalette.darkSkeletonHighlight,
    snackbarBackground: AppPalette.mist,
    snackbarForeground: AppPalette.ink,
    snackbarAction: AppPalette.amberDeep,
    cardShadow: Color(0x66000000),
  );

  /// Accessible brand tone for small text and filled controls with labels.
  final Color brandStrong;
  final Color onBrandStrong;

  /// Secondary text: meta rows and read notices. Still meets AA contrast.
  final Color muted;

  /// Card background for read notices, so they recede behind unread ones.
  final Color readSurface;
  final Color errorSoft;
  final Color skeleton;
  final Color skeletonHighlight;
  final Color snackbarBackground;
  final Color snackbarForeground;
  final Color snackbarAction;

  /// Soft shadow that lifts unread cards above read ones.
  final Color cardShadow;

  @override
  AppColors copyWith({
    Color? brandStrong,
    Color? onBrandStrong,
    Color? muted,
    Color? readSurface,
    Color? errorSoft,
    Color? skeleton,
    Color? skeletonHighlight,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? snackbarAction,
    Color? cardShadow,
  }) {
    return AppColors(
      brandStrong: brandStrong ?? this.brandStrong,
      onBrandStrong: onBrandStrong ?? this.onBrandStrong,
      muted: muted ?? this.muted,
      readSurface: readSurface ?? this.readSurface,
      errorSoft: errorSoft ?? this.errorSoft,
      skeleton: skeleton ?? this.skeleton,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brandStrong: Color.lerp(brandStrong, other.brandStrong, t)!,
      onBrandStrong: Color.lerp(onBrandStrong, other.onBrandStrong, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      snackbarBackground: Color.lerp(
        snackbarBackground,
        other.snackbarBackground,
        t,
      )!,
      snackbarForeground: Color.lerp(
        snackbarForeground,
        other.snackbarForeground,
        t,
      )!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}
