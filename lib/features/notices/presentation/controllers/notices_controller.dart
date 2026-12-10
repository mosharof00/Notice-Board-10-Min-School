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
    @Default({}) Map<String, Object> pendingUnreads,
    @Default({}) Set<String> pendingBulkIds,
    @Default(false) bool isRefreshing,
  }) = _NoticesState;

  bool get isMarkingAll => pendingBulkIds.isNotEmpty;

  // Pending saves sit on top of confirmed state. Removing a failed operation
  // cannot roll back another operation's success.
  Iterable<Notice> get notices => feed.notices.map((notice) {
    if (pendingUnreads.containsKey(notice.id)) {
      return notice.isRead ? notice.copyWith(isRead: false) : notice;
    }
    final readPending =
        pendingReads.containsKey(notice.id) ||
        pendingBulkIds.contains(notice.id);
    return !notice.isRead && readPending
        ? notice.copyWith(isRead: true)
        : notice;
  });

  /// A notice with a save in flight ignores further taps and swipes.
  bool isSaving(String id) =>
      pendingReads.containsKey(id) || pendingUnreads.containsKey(id);

  int get unreadCount => notices.where(NoticeFilter.unread.matches).length;
}

Duration? _manualRetry(int _, Object _) => null;

@Riverpod(keepAlive: true, retry: _manualRetry)
class NoticesController extends _$NoticesController {
  /// Saves confirmed while a refresh is in flight, re-applied to its result
  /// so a slower refresh can't undo them.
  Map<String, bool>? _savedDuringRefresh;

  @override
  Future<NoticesState> build() async {
    final feed = await ref.watch(noticeRepositoryProvider).fetchNotices();
    return NoticesState(feed: feed);
  }

  Future<NoticeActionResult> refresh() async {
    // From the error view, reload with skeletons rather than over stale data.
    final previous = state.hasError ? null : state.value;
    if (state.isLoading || (previous?.isRefreshing ?? false)) {
      return NoticeActionResult.ignored;
    }

    if (previous == null) {
      state = const AsyncLoading();
    } else {
      state = AsyncData(previous.copyWith(isRefreshing: true));
    }

    final operationRef = ref;
    final concurrentSaves = _savedDuringRefresh = <String, bool>{};
    try {
      final feed = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (!operationRef.mounted) return NoticeActionResult.ignored;

      final current = state.value ?? NoticesState(feed: feed);
      state = AsyncData(
        current.copyWith(
          feed: _applyReadState(feed, concurrentSaves),
          isRefreshing: false,
        ),
      );
      return NoticeActionResult.succeeded;
    } catch (error, stackTrace) {
      if (!operationRef.mounted) return NoticeActionResult.ignored;

      // Keep notices on screen if there are any; with nothing to keep, the
      // full error view (with Retry) is more honest than an empty board.
      final current = state.value;
      state = current == null || current.feed.notices.isEmpty
          ? AsyncError(error, stackTrace)
          : AsyncData(current.copyWith(isRefreshing: false));
      return NoticeActionResult.failed;
    } finally {
      if (identical(_savedDuringRefresh, concurrentSaves)) {
        _savedDuringRefresh = null;
      }
    }
  }

  Future<NoticeActionResult> markRead(String id) async {
    final current = state.value;
    if (current == null ||
        current.pendingUnreads.containsKey(id) ||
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

    if (saved) _savedDuringRefresh?[id] = true;
    state = AsyncData(
      latest.copyWith(
        feed: saved ? _applyReadState(latest.feed, {id: true}) : latest.feed,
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
    final changes = {for (final id in ids) id: true};
    if (saved) _savedDuringRefresh?.addAll(changes);
    state = AsyncData(
      latest.copyWith(
        feed: saved ? _applyReadState(latest.feed, changes) : latest.feed,
        pendingBulkIds: const {},
      ),
    );
    return saved ? NoticeActionResult.succeeded : NoticeActionResult.failed;
  }

  /// Optimistically marks a read notice unread (swipe, or undo of a read).
  /// Rolls back if the save fails.
  Future<NoticeActionResult> markUnread(String id) async {
    final current = state.value;
    if (current == null ||
        current.isSaving(id) ||
        current.pendingBulkIds.contains(id) ||
        !current.notices.any((notice) => notice.id == id && notice.isRead)) {
      return NoticeActionResult.ignored;
    }

    final token = Object();
    state = AsyncData(
      current.copyWith(pendingUnreads: {...current.pendingUnreads, id: token}),
    );
    final operationRef = ref;
    var saved = false;
    try {
      await ref.read(noticeRepositoryProvider).markAsUnread(id);
      saved = true;
    } on Exception {
      // Dropping the overlay below restores the confirmed read state.
    }

    if (!operationRef.mounted) return NoticeActionResult.ignored;
    final latest = state.requireValue;
    if (!identical(latest.pendingUnreads[id], token)) {
      return NoticeActionResult.ignored;
    }

    if (saved) _savedDuringRefresh?[id] = false;
    state = AsyncData(
      latest.copyWith(
        feed: saved ? _applyReadState(latest.feed, {id: false}) : latest.feed,
        pendingUnreads: {...latest.pendingUnreads}..remove(id),
      ),
    );
    return saved ? NoticeActionResult.succeeded : NoticeActionResult.failed;
  }

  NoticeFeed _applyReadState(NoticeFeed feed, Map<String, bool> changes) {
    return feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          switch (changes[notice.id]) {
            final isRead? when isRead != notice.isRead => notice.copyWith(
              isRead: isRead,
            ),
            _ => notice,
          },
      ],
    );
  }
}
