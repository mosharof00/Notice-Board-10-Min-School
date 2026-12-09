import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/relative_time_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/notice.dart';

/// A notice that opens in place. Unread notices stand out through several
/// cues at once, so colour is never the only signal: a semibold title, a
/// "New" label with a dot, an accent bar, a filled icon and a raised card.
/// Read notices recede: flat card, regular weight, muted text.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    required this.onOpenLink,
    super.key,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<Uri> onOpenLink;

  static const Duration _animation = Duration(milliseconds: 240);

  @override
  Widget build(BuildContext context) {
    final unread = !notice.isRead;
    final spacing = context.spacing;
    final radius = context.radii.lgAll;
    final colors = context.colors;
    final scheme = context.colorScheme;
    final language = context.locale.languageCode;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _animation;

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: unread ? scheme.surface : colors.readSurface,
        borderRadius: radius,
        border: Border.all(
          color: expanded ? scheme.primary : scheme.outlineVariant,
        ),
        boxShadow: [
          if (unread || expanded)
            BoxShadow(
              color: colors.cardShadow,
              blurRadius: spacing.lg,
              offset: Offset(0, spacing.xs),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: duration,
                width: unread ? spacing.xs : 0,
                color: scheme.primary,
              ),
            ),
            AnimatedSize(
              alignment: Alignment.topCenter,
              duration: duration,
              curve: Curves.easeOutCubic,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    button: true,
                    expanded: expanded,
                    value: context.tr(
                      unread
                          ? LocaleKeys.a11y_unread_notice
                          : LocaleKeys.a11y_read_notice,
                    ),
                    hint: context.tr(
                      expanded
                          ? LocaleKeys.a11y_close_hint
                          : LocaleKeys.a11y_open_hint,
                    ),
                    child: InkWell(
                      onTap: onTap,
                      child: Padding(
                        padding: EdgeInsets.all(spacing.lg),
                        child: Row(
                          spacing: spacing.md,
                          children: [
                            CategoryIconTile(
                              category: notice.category,
                              unread: unread,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: spacing.xxs,
                                children: [
                                  Text(
                                    notice.title.forLanguage(language),
                                    maxLines: expanded ? null : 2,
                                    overflow: expanded
                                        ? TextOverflow.visible
                                        : TextOverflow.ellipsis,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          color: unread
                                              ? scheme.onSurface
                                              : colors.muted,
                                          fontWeight: unread
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                  _NoticeMeta(
                                    category: notice.category,
                                    time: context.relativeTime(
                                      notice.publishedAt,
                                      now: serverTime,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (unread) const _NewLabel(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (expanded)
                    _NoticeBody(
                      notice: notice,
                      language: language,
                      onOpenLink: onOpenLink,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The full text, revealed in place with a gentle fade.
class _NoticeBody extends StatelessWidget {
  const _NoticeBody({
    required this.notice,
    required this.language,
    required this.onOpenLink,
  });

  final Notice notice;
  final String language;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : NoticeCard._animation,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          spacing.lg,
          0,
          spacing.lg,
          spacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing.md,
          children: [
            Divider(height: spacing.xxs),
            Text(
              notice.body.forLanguage(language),
              style: context.textTheme.bodyLarge,
            ),
            if (notice.link case final link?)
              AttachmentChip(link: link, onOpen: () => onOpenLink(link)),
          ],
        ),
      ),
    );
  }
}

/// Shown when a notice links to a file, labelled with the file name.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({required this.link, required this.onOpen, super.key});

  final Uri link;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(LocaleKeys.attachment_label);
    final fileName = link.pathSegments.lastWhere(
      (segment) => segment.isNotEmpty,
      orElse: () => link.host,
    );

    return Semantics(
      label: '$label: $fileName',
      button: true,
      excludeSemantics: true,
      child: ActionChip(
        avatar: Icon(
          Icons.attach_file_rounded,
          color: context.colors.brandStrong,
        ),
        label: Text(fileName),
        onPressed: onOpen,
      ),
    );
  }
}

/// Text label plus dot, so "unread" never depends on colour alone.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.brandStrong;
    final dot = context.spacing.sm;

    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: context.spacing.xs + context.spacing.xxs,
        children: [
          Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Text(
            context.tr(LocaleKeys.notices_new_label),
            style: context.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({
    required this.category,
    required this.unread,
    super.key,
  });

  final NoticeCategory category;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final icon = switch ((category, unread)) {
      (NoticeCategory.exams, true) => Icons.assignment_rounded,
      (NoticeCategory.exams, false) => Icons.assignment_outlined,
      (NoticeCategory.classes, true) => Icons.videocam_rounded,
      (NoticeCategory.classes, false) => Icons.videocam_outlined,
      (_, true) => Icons.campaign_rounded,
      (_, false) => Icons.campaign_outlined,
    };
    final scheme = context.colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: context.spacing.xxxl,
        height: context.spacing.xxxl,
        decoration: BoxDecoration(
          color: unread ? scheme.primaryContainer : scheme.outlineVariant,
          borderRadius: context.radii.mdAll,
        ),
        child: Icon(
          icon,
          color: unread ? context.colors.brandStrong : context.colors.muted,
        ),
      ),
    );
  }
}

/// "2 h ago · Exams", as in the wireframe.
class _NoticeMeta extends StatelessWidget {
  const _NoticeMeta({required this.category, required this.time});

  final NoticeCategory category;
  final String time;

  @override
  Widget build(BuildContext context) {
    final categoryKey = switch (category) {
      NoticeCategory.exams => LocaleKeys.category_exams,
      NoticeCategory.classes => LocaleKeys.category_classes,
      NoticeCategory.general => LocaleKeys.category_general,
      NoticeCategory.unknown => null,
    };

    return Text(
      [time, if (categoryKey != null) context.tr(categoryKey)].join(' · '),
      style: context.textTheme.bodySmall?.copyWith(color: context.colors.muted),
    );
  }
}
