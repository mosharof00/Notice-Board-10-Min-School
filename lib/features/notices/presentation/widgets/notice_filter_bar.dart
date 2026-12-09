import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/notice.dart';

/// One single-select row of filters, as in the wireframe:
/// All · Unread (n) · Exams · Classes · General.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  static String labelKey(NoticeFilter filter) => switch (filter) {
    NoticeFilter.all => LocaleKeys.filters_all,
    NoticeFilter.unread => LocaleKeys.filters_unread,
    NoticeFilter.exams => LocaleKeys.category_exams,
    NoticeFilter.classes => LocaleKeys.category_classes,
    NoticeFilter.general => LocaleKeys.category_general,
  };

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      child: Row(
        spacing: spacing.sm,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: spacing.xs,
                children: [
                  Text(context.tr(labelKey(filter))),
                  if (filter == NoticeFilter.unread && unreadCount > 0)
                    _ChipCount(
                      count: unreadCount,
                      selected: selected == filter,
                    ),
                ],
              ),
              selected: selected == filter,
              onSelected: (_) => onSelected(filter),
            ),
        ],
      ),
    );
  }
}

class _ChipCount extends StatelessWidget {
  const _ChipCount({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = NumberFormat.decimalPattern(context.locale.toLanguageTag())
        .format(count);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.xs + context.spacing.xxs,
      ),
      decoration: BoxDecoration(
        color: selected ? colors.onBrandStrong : colors.brandStrong,
        borderRadius: context.radii.pillAll,
      ),
      child: Text(
        text,
        style: context.textTheme.labelSmall?.copyWith(
          color: selected ? colors.brandStrong : colors.onBrandStrong,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
