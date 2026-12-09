import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Centered icon, title, message and optional action. Shared by the empty,
/// "all caught up", error and not-found screens so they look like one family.
class StateMessageView extends StatelessWidget {
  const StateMessageView({
    required this.icon,
    required this.title,
    this.message,
    this.iconColor,
    this.iconBackground,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Color? iconColor;
  final Color? iconBackground;
  final Widget? action;

  static const double _badgeSize = 80;
  static const double _iconSize = 36;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final textTheme = context.textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xxl,
          vertical: spacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: _badgeSize,
                height: _badgeSize,
                decoration: BoxDecoration(
                  color: iconBackground ?? context.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: _iconSize,
                  color: iconColor ?? context.colorScheme.primary,
                ),
              ),
            ),
            SizedBox(height: spacing.lg),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              SizedBox(height: spacing.xs),
              Text(
                message!,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.colors.muted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[SizedBox(height: spacing.lg), action!],
          ],
        ),
      ),
    );
  }
}
