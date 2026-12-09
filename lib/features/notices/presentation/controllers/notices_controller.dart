import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

enum NoticeActionResult { ignored, succeeded, failed }

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required NoticeFeed feed,
    @Default({}) Map<String, Object> pendingReads,
    @Default({}) Set<String> pendingBulkIds,
    @Default(false) bool isRefreshing,
  }) = _NoticesState;

  bool get isMarkingAll => pendingBulkIds.isNotEmpty;

  // Pending reads sit on top of confirmed state. Removing a failed operation
  // cannot roll back another operation's success.
  Iterable<Notice> get notices => feed.notices.map(
    (notice) =>
        !notice.isRead &&
            (pendingReads.containsKey(notice.id) ||
                pendingBulkIds.contains(notice.id))
        ? notice.copyWith(isRead: true)
        : notice,
  );

  int get unreadCount => notices.where(NoticeFilter.unread.matches).length;
}

Duration? _manualRetry(int _, Object _) => null;

@Riverpod(keepAlive: true, retry: _manualRetry)
class NoticesController extends _$NoticesController {
  Set<String>? _readsDuringRefresh;

  @override
  Future<NoticesState> build() async {
    final feed = await ref.watch(noticeRepositoryProvider).fetchNotices();
    return NoticesState(feed: feed);
  }

  Future<NoticeActionResult> refresh() async {
    final previous = state.value;
    if (state.isLoading || (previous?.isRefreshing ?? false)) {
      return NoticeActionResult.ignored;
    }

    if (previous == null) {
      state = const AsyncLoading();
    } else {
      state = AsyncData(previous.copyWith(isRefreshing: true));
    }

    final operationRef = ref;
    final concurrentReads = _readsDuringRefresh = <String>{};
    try {
      final feed = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (!operationRef.mounted) return NoticeActionResult.ignored;

      final current = state.value ?? NoticesState(feed: feed);
      state = AsyncData(
        current.copyWith(
          feed: _applyReadIds(feed, concurrentReads),
          isRefreshing: false,
        ),
      );
      return NoticeActionResult.succeeded;
    } catch (error, stackTrace) {
      if (!operationRef.mounted) return NoticeActionResult.ignored;

      final current = state.value;
      state = current == null
          ? AsyncError(error, stackTrace)
          : AsyncData(current.copyWith(isRefreshing: false));
      return NoticeActionResult.failed;
    } finally {
      if (identical(_readsDuringRefresh, concurrentReads)) {
        _readsDuringRefresh = null;
      }
    }
  }

  Future<NoticeActionResult> markRead(String id) async {
    final current = state.value;
    if (current == null ||
        !current.notices.any((notice) => notice.id == id && !notice.isRead)) {
      return NoticeActionResult.ignored;
    }

    final token = Object();
    state = AsyncData(
      current.copyWith(pendingReads: {...current.pendingReads, id: token}),
    );
    final operationRef = ref;
    var saved = false;
    try {
      await ref.read(noticeRepositoryProvider).markAsRead(id);
      saved = true;
    } on Exception {
      // Report failure after checking whether another save already covers it.
    }

    if (!operationRef.mounted) return NoticeActionResult.ignored;
    final latest = state.requireValue;
    if (!identical(latest.pendingReads[id], token)) {
      return NoticeActionResult.ignored;
    }

    if (saved) _readsDuringRefresh?.add(id);
    state = AsyncData(
      latest.copyWith(
        feed: saved ? _applyReadIds(latest.feed, {id}) : latest.feed,
        pendingReads: {...latest.pendingReads}..remove(id),
      ),
    );
    if (saved) return NoticeActionResult.succeeded;
    final stillCovered =
        latest.pendingBulkIds.contains(id) ||
        !latest.feed.notices.any((notice) => notice.id == id && !notice.isRead);
    return stillCovered
        ? NoticeActionResult.ignored
        : NoticeActionResult.failed;
  }

  Future<NoticeActionResult> markAllRead() async {
    final current = state.value;
    if (current == null || current.isMarkingAll || current.unreadCount == 0) {
      return NoticeActionResult.ignored;
    }

    // Include unconfirmed single reads so a successful bulk save also persists
    // them if their individual request failed.
    final ids = {
      for (final notice in current.feed.notices)
        if (!notice.isRead) notice.id,
    };
    state = AsyncData(current.copyWith(pendingBulkIds: ids));

    final operationRef = ref;
    var saved = false;
    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead(ids);
      saved = true;
    } on Exception {
      // Clearing the optimistic overlay exposes only unconfirmed notices.
    }

    if (!operationRef.mounted) return NoticeActionResult.ignored;
    final latest = state.requireValue;
    if (saved) _readsDuringRefresh?.addAll(ids);
    state = AsyncData(
      latest.copyWith(
        feed: saved ? _applyReadIds(latest.feed, ids) : latest.feed,
        pendingBulkIds: const {},
      ),
    );
    return saved ? NoticeActionResult.succeeded : NoticeActionResult.failed;
  }

  NoticeFeed _applyReadIds(NoticeFeed feed, Set<String> ids) {
    return feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          if (!notice.isRead && ids.contains(notice.id))
            notice.copyWith(isRead: true)
          else
            notice,
      ],
    );
  }
}
