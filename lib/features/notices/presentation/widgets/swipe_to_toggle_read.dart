import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

/// Swipe either way to flip a notice between read and unread. The card
/// springs back instead of leaving the list; the screen confirms the change
/// with an Undo snackbar. Screen-reader users get the same action from the
/// accessibility actions menu.
class SwipeToToggleRead extends StatelessWidget {
  const SwipeToToggleRead({
    required this.noticeId,
    required this.isRead,
    required this.onToggle,
    required this.child,
    super.key,
  });

  final String noticeId;
  final bool isRead;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(
      isRead ? LocaleKeys.actions_mark_unread : LocaleKeys.actions_mark_read,
    );
    final icon = isRead
        ? Icons.mark_email_unread_outlined
        : Icons.mark_email_read_outlined;

    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onToggle},
      child: Dismissible(
        key: ValueKey('swipe-$noticeId'),
        confirmDismiss: (_) async {
          onToggle();
          return false;
        },
        background: _SwipeBackground(
          label: label,
          icon: icon,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          label: label,
          icon: icon,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: child,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.label,
    required this.icon,
    required this.alignment,
  });

  final String label;
  final IconData icon;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final foreground = context.colorScheme.onPrimaryContainer;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: context.spacing.xl),
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer,
        borderRadius: context.radii.lgAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: context.spacing.sm,
        children: [
          Icon(icon, color: context.colors.brandStrong),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelLarge?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
