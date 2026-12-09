import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/relative_time_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = !notice.isRead;
    final spacing = context.spacing;
    final language = context.locale.languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: unread ? context.colorScheme.surface : context.colors.readSurface,
      child: Stack(
        children: [
          if (unread)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: spacing.xs,
              child: ColoredBox(color: context.colors.brandStrong),
            ),
          AnimatedSize(
            alignment: Alignment.topCenter,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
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
                              spacing: spacing.xs,
                              children: [
                                Text(
                                  notice.title.forLanguage(language),
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(
                                        color: unread
                                            ? context.colorScheme.onSurface
                                            : context.colors.muted,
                                        fontWeight: unread
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                ),
                                _NoticeMeta(
                                  category: notice.category,
                                  time: context.relativeTime(
                                    notice.publishedAt,
                                    now: serverTime,
                                  ),
                                  unread: unread,
                                ),
                              ],
                            ),
                          ),
                          ExcludeSemantics(
                            child: Icon(
                              expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: context.colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (expanded)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      spacing.lg,
                      0,
                      spacing.lg,
                      spacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        Text(
                          notice.body.forLanguage(language),
                          style: context.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
              ],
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
      (NoticeCategory.classes, true) => Icons.video_camera_front_rounded,
      (NoticeCategory.classes, false) => Icons.video_camera_front_outlined,
      (_, true) => Icons.campaign_rounded,
      (_, false) => Icons.campaign_outlined,
    };

    return ExcludeSemantics(
      child: Container(
        width: context.spacing.xxxl,
        height: context.spacing.xxxl,
        decoration: BoxDecoration(
          color: unread
              ? context.colorScheme.primaryContainer
              : context.colorScheme.outlineVariant,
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

class _NoticeMeta extends StatelessWidget {
  const _NoticeMeta({
    required this.category,
    required this.time,
    required this.unread,
  });

  final NoticeCategory category;
  final String time;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final categoryKey = switch (category) {
      NoticeCategory.exams => LocaleKeys.category_exams,
      NoticeCategory.classes => LocaleKeys.category_classes,
      NoticeCategory.general => LocaleKeys.category_general,
      NoticeCategory.unknown => null,
    };
    final textStyle = context.textTheme.bodySmall?.copyWith(
      color: context.colors.muted,
    );

    return Wrap(
      spacing: context.spacing.sm,
      runSpacing: context.spacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(time, style: textStyle),
        if (categoryKey != null)
          Text(context.tr(categoryKey), style: textStyle),
        if (unread)
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: context.radii.pillAll,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.spacing.sm,
                  vertical: context.spacing.xxs,
                ),
                child: Text(
                  context.tr(LocaleKeys.notices_new_label),
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.colors.brandStrong,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
