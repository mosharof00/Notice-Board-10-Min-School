import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

/// "Notices" with a live unread badge on the left and "Mark all read" on the
/// right, as in the wireframe. Stays pinned while the list scrolls.
class NoticesAppBar extends StatelessWidget {
  const NoticesAppBar({
    required this.unreadCount,
    required this.onMarkAllRead,
    required this.onOpenSettings,
    super.key,
  });

  /// `null` until the first load finishes, which hides the badge and action.
  final int? unreadCount;
  final VoidCallback? onMarkAllRead;
  final VoidCallback onOpenSettings;

  /// Below this width, or at large text sizes, "Mark all read" becomes an
  /// icon button so the title and badge never get squeezed out.
  static const double _compactWidth = 360;
  static const double _compactTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final count = unreadCount;
    final compact =
        MediaQuery.sizeOf(context).width < _compactWidth ||
        MediaQuery.textScalerOf(context).scale(1) > _compactTextScale;
    final markAllLabel = context.tr(LocaleKeys.notices_mark_all_read);

    return SliverAppBar(
      pinned: true,
      titleSpacing: context.spacing.lg,
      title: Row(
        spacing: context.spacing.sm,
        children: [
          Flexible(
            child: Text(
              context.tr(LocaleKeys.notices_title),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (count != null) UnreadBadge(count: count),
        ],
      ),
      actions: [
        if (count != null)
          compact
              ? IconButton(
                  tooltip: markAllLabel,
                  icon: const Icon(Icons.done_all_rounded),
                  color: context.colors.brandStrong,
                  onPressed: onMarkAllRead,
                )
              : TextButton(onPressed: onMarkAllRead, child: Text(markAllLabel)),
        IconButton(
          tooltip: context.tr(LocaleKeys.settings_title),
          icon: const Icon(Icons.tune_rounded),
          onPressed: onOpenSettings,
        ),
        SizedBox(width: context.spacing.xs),
      ],
    );
  }
}

/// Compact count bubble that animates as notices are read. Screen readers
/// hear the full phrase, e.g. "3 unread notices".
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final languageTag = context.locale.toLanguageTag();
    final numbers = NumberFormat.decimalPattern(languageTag);
    final label = context.plural(
      LocaleKeys.notices_unread_count,
      count,
      format: numbers,
    );
    final colors = context.colors;
    final hasUnread = count > 0;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Semantics(
      label: label,
      liveRegion: true,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        constraints: BoxConstraints(minWidth: context.spacing.xl),
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.sm,
          vertical: context.spacing.xxs,
        ),
        decoration: BoxDecoration(
          color: hasUnread
              ? colors.brandStrong
              : context.colorScheme.outlineVariant,
          borderRadius: context.radii.pillAll,
        ),
        child: AnimatedSwitcher(
          duration: duration,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Text(
            numbers.format(count),
            key: ValueKey(count),
            textAlign: TextAlign.center,
            style: context.textTheme.labelLarge?.copyWith(
              color: hasUnread ? colors.onBrandStrong : colors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
