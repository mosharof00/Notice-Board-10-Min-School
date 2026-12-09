import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';

class NoticeListSkeleton extends StatelessWidget {
  const NoticeListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr(LocaleKeys.states_loading),
      liveRegion: true,
      excludeSemantics: true,
      child: Column(
        spacing: context.spacing.md,
        children: List<Widget>.filled(5, const _SkeletonRow()),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final placeholders = Row(
      spacing: spacing.md,
      children: [
        _SkeletonBlock(width: spacing.xxxl, height: spacing.xxxl),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.sm,
            children: [
              FractionallySizedBox(
                widthFactor: 0.75,
                child: _SkeletonBlock(height: spacing.lg),
              ),
              FractionallySizedBox(
                widthFactor: 0.45,
                child: _SkeletonBlock(height: spacing.md),
              ),
            ],
          ),
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: MediaQuery.disableAnimationsOf(context)
            ? placeholders
            : Shimmer.fromColors(
                baseColor: context.colors.skeleton,
                highlightColor: context.colors.skeletonHighlight,
                child: placeholders,
              ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.skeleton,
        borderRadius: context.radii.smAll,
      ),
    );
  }
}
