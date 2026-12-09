import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/notice.dart';

class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    const filters = {
      NoticeFilter.all: LocaleKeys.filters_all,
      NoticeFilter.unread: LocaleKeys.filters_unread,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: context.spacing.sm,
        children: [
          for (final entry in filters.entries)
            ChoiceChip(
              label: Text(context.tr(entry.value)),
              selected: selected == entry.key,
              onSelected: (_) => onSelected(entry.key),
            ),
        ],
      ),
    );
  }
}
