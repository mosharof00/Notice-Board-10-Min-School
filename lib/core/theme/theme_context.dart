import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Short, typed access to theme values: `context.spacing.md`,
/// `context.colors.muted`, `context.textTheme.titleMedium`.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  AppSpacing get spacing => theme.extension<AppSpacing>()!;
  AppRadii get radii => theme.extension<AppRadii>()!;
  AppColors get colors => theme.extension<AppColors>()!;
}
