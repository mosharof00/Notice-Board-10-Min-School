import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    required this.unreadCount,
    required this.onMarkAllRead,
    super.key,
  });

  final int unreadCount;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: context.spacing.sm,
      runSpacing: context.spacing.xs,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UnreadBadge(count: unreadCount),
        TextButton.icon(
          onPressed: onMarkAllRead,
          icon: const Icon(Icons.done_all_rounded),
          label: Text(context.tr(LocaleKeys.notices_mark_all_read)),
        ),
      ],
    );
  }
}

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = context.plural(
      LocaleKeys.notices_unread_count,
      count,
      format: NumberFormat.decimalPattern(context.locale.toLanguageTag()),
    );
    final color = context.colors.brandStrong;
    return Semantics(
      label: label,
      liveRegion: true,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.primaryContainer,
          borderRadius: context.radii.pillAll,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.spacing.md,
            vertical: context.spacing.sm,
          ),
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: Text(
              label,
              key: ValueKey(label),
              style: context.textTheme.labelLarge?.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
