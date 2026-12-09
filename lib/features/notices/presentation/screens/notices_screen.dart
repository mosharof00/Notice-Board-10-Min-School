import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/state_message_view.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';
import '../../domain/notice.dart';
import '../controllers/notice_view_controller.dart';
import '../controllers/notices_controller.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_list_skeleton.dart';
import '../widgets/notices_header.dart';
import '../widgets/swipe_to_toggle_read.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  static const _maxContentWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final load = ref.watch(noticesControllerProvider);
    final view = ref.watch(noticeViewControllerProvider);
    final data = load.value;
    final unread = ref.watch(unreadCountProvider);
    final visible = ref.watch(visibleNoticesProvider);
    final spacing = context.spacing;
    // Like the wireframe, an empty board shows just the title: no badge,
    // filters or "Mark all read" until there is something to act on.
    final hasNotices = data != null && data.feed.notices.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: RefreshIndicator(
              semanticsLabel: context.tr(LocaleKeys.common_refresh),
              onRefresh: () => _refresh(context, ref),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  NoticesAppBar(
                    unreadCount: hasNotices ? unread : null,
                    onMarkAllRead:
                        !hasNotices || unread == 0 || data.isMarkingAll
                        ? null
                        : () => _markAllRead(context, ref),
                    onOpenSettings: () => showSettingsSheet(context),
                  ),
                  if (hasNotices)
                    PinnedHeaderSliver(
                      child: ColoredBox(
                        color: context.theme.scaffoldBackgroundColor,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: spacing.xs,
                            bottom: spacing.md,
                          ),
                          child: NoticeFilterBar(
                            selected: view.filter,
                            unreadCount: unread,
                            onSelected: ref
                                .read(noticeViewControllerProvider.notifier)
                                .selectFilter,
                          ),
                        ),
                      ),
                    ),
                  if (load.isLoading)
                    SliverPadding(
                      padding: EdgeInsets.all(spacing.lg),
                      sliver: const SliverToBoxAdapter(
                        child: NoticeListSkeleton(),
                      ),
                    )
                  else if (load.hasError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _LoadError(
                        failure: AppFailure.from(load.error!),
                        onRetry: () => _refresh(context, ref),
                      ),
                    )
                  else if (data != null && visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyNotices(
                        hasNotices: data.feed.notices.isNotEmpty,
                        filter: view.filter,
                      ),
                    )
                  else if (data != null)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        spacing.lg,
                        0,
                        spacing.lg,
                        MediaQuery.paddingOf(context).bottom + spacing.xl,
                      ),
                      sliver: SliverList.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.md),
                        itemBuilder: (_, index) {
                          final notice = visible[index];
                          return SwipeToToggleRead(
                            key: ValueKey(notice.id),
                            noticeId: notice.id,
                            isRead: notice.isRead,
                            onToggle: () => _swipeToggle(context, ref, notice),
                            child: NoticeCard(
                              notice: notice,
                              serverTime: data.feed.serverTime,
                              expanded: view.expandedId == notice.id,
                              onTap: () => _toggleNotice(context, ref, notice),
                              onOpenLink: (link) => _openLink(context, link),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final previous = ref.read(noticesControllerProvider).value;
    final result = await ref.read(noticesControllerProvider.notifier).refresh();
    if (!context.mounted) return;
    if (result == NoticeActionResult.succeeded) {
      ref.read(noticeViewControllerProvider.notifier).clearStickyNotices();
    } else if (result == NoticeActionResult.failed && previous != null) {
      _showRetry(
        context,
        previous.feed.notices.isNotEmpty
            ? LocaleKeys.feedback_refresh_failed
            : LocaleKeys.states_error_title,
        () => _refresh(context, ref),
      );
    }
  }

  Future<void> _toggleNotice(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final opened = ref
        .read(noticeViewControllerProvider.notifier)
        .toggleExpanded(notice);
    if (opened && !notice.isRead) {
      unawaited(HapticFeedback.selectionClick());
      await _markRead(context, ref, notice.id);
    }
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, String id) async {
    final result = await ref
        .read(noticesControllerProvider.notifier)
        .markRead(id);
    if (context.mounted && result == NoticeActionResult.failed) {
      _showRetry(
        context,
        LocaleKeys.feedback_mark_read_failed,
        () => _markRead(context, ref, id),
      );
    }
  }

  Future<void> _markUnread(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final result = await ref
        .read(noticesControllerProvider.notifier)
        .markUnread(id);
    if (context.mounted && result == NoticeActionResult.failed) {
      _showRetry(
        context,
        LocaleKeys.feedback_mark_unread_failed,
        () => _markUnread(context, ref, id),
      );
    }
  }

  /// Swipe flips the read state and offers Undo; a failed save rolls back
  /// and offers Retry instead.
  Future<void> _swipeToggle(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    unawaited(HapticFeedback.lightImpact());
    final controller = ref.read(noticesControllerProvider.notifier);
    final id = notice.id;

    if (notice.isRead) {
      final result = await controller.markUnread(id);
      if (!context.mounted) return;
      switch (result) {
        case NoticeActionResult.succeeded:
          _showUndo(
            context,
            LocaleKeys.feedback_marked_unread,
            () => _markRead(context, ref, id),
          );
        case NoticeActionResult.failed:
          _showRetry(
            context,
            LocaleKeys.feedback_mark_unread_failed,
            () => _markUnread(context, ref, id),
          );
        case NoticeActionResult.ignored:
          break;
      }
      return;
    }

    ref.read(noticeViewControllerProvider.notifier).keepVisible(id);
    final result = await controller.markRead(id);
    if (!context.mounted) return;
    switch (result) {
      case NoticeActionResult.succeeded:
        _showUndo(
          context,
          LocaleKeys.feedback_marked_read,
          () => _markUnread(context, ref, id),
        );
      case NoticeActionResult.failed:
        _showRetry(
          context,
          LocaleKeys.feedback_mark_read_failed,
          () => _markRead(context, ref, id),
        );
      case NoticeActionResult.ignored:
        break;
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(noticesControllerProvider.notifier)
        .markAllRead();
    if (context.mounted && result == NoticeActionResult.failed) {
      _showRetry(
        context,
        LocaleKeys.feedback_mark_all_failed,
        () => _markAllRead(context, ref),
      );
    }
  }

  Future<void> _openLink(BuildContext context, Uri link) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedMessage = context.tr(LocaleKeys.feedback_link_failed);
    final opened = await launchUrl(
      link,
      mode: LaunchMode.externalApplication,
    ).catchError((Object _) => false);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  void _showUndo(BuildContext context, String messageKey, VoidCallback undo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.tr(messageKey)),
          action: SnackBarAction(
            label: context.tr(LocaleKeys.common_undo),
            onPressed: undo,
          ),
        ),
      );
  }

  void _showRetry(BuildContext context, String messageKey, VoidCallback retry) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.tr(messageKey)),
          action: SnackBarAction(
            label: context.tr(LocaleKeys.common_retry),
            onPressed: retry,
          ),
        ),
      );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return StateMessageView(
      icon: Icons.error_outline_rounded,
      iconColor: context.colorScheme.error,
      iconBackground: context.colors.errorSoft,
      title: context.tr(LocaleKeys.states_error_title),
      message: context.tr(failure.messageKey),
      action: FilledButton(
        onPressed: onRetry,
        child: Text(context.tr(LocaleKeys.common_retry)),
      ),
    );
  }
}

class _EmptyNotices extends StatelessWidget {
  const _EmptyNotices({required this.hasNotices, required this.filter});

  final bool hasNotices;
  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final (icon, title, message) = switch ((hasNotices, filter)) {
      (false, _) || (_, NoticeFilter.all) => (
        Icons.campaign_outlined,
        LocaleKeys.states_empty_title,
        LocaleKeys.states_empty_message,
      ),
      (_, NoticeFilter.unread) => (
        Icons.done_all_rounded,
        LocaleKeys.states_caught_up_title,
        LocaleKeys.states_caught_up_message,
      ),
      _ => (
        Icons.inbox_outlined,
        LocaleKeys.states_category_empty_title,
        LocaleKeys.states_category_empty_message,
      ),
    };
    return StateMessageView(
      icon: icon,
      title: context.tr(title),
      message: context.tr(message),
    );
  }
}
