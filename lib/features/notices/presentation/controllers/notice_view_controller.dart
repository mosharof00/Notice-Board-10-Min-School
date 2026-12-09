import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import 'notices_controller.dart';

part 'notice_view_controller.g.dart';

typedef NoticeViewState = ({
  NoticeFilter filter,
  String? expandedId,
  Set<String> stickyIds,
});

@Riverpod(keepAlive: true)
class NoticeViewController extends _$NoticeViewController {
  @override
  NoticeViewState build() =>
      (filter: NoticeFilter.all, expandedId: null, stickyIds: const {});

  void selectFilter(NoticeFilter filter) {
    if (filter == state.filter) return;
    state = (filter: filter, expandedId: null, stickyIds: const {});
  }

  /// Returns whether the card opened. The screen starts a read only on open.
  bool toggleExpanded(Notice notice) {
    final opening = state.expandedId != notice.id;
    final keepVisible =
        opening && state.filter == NoticeFilter.unread && !notice.isRead;
    state = (
      filter: state.filter,
      expandedId: opening ? notice.id : null,
      stickyIds: keepVisible
          ? Set.unmodifiable({...state.stickyIds, notice.id})
          : state.stickyIds,
    );
    return opening;
  }

  /// Keeps a notice in the Unread view after it is read in place, so the list
  /// doesn't jump under the student's finger.
  void keepVisible(String id) {
    if (state.filter != NoticeFilter.unread) return;
    state = (
      filter: state.filter,
      expandedId: state.expandedId,
      stickyIds: Set.unmodifiable({...state.stickyIds, id}),
    );
  }

  void clearStickyNotices() {
    state = (
      filter: state.filter,
      expandedId: state.stickyIds.contains(state.expandedId)
          ? null
          : state.expandedId,
      stickyIds: const {},
    );
  }
}

@riverpod
List<Notice> visibleNotices(Ref ref) {
  final view = ref.watch(noticeViewControllerProvider);
  final notices = ref.watch(noticesControllerProvider).value?.notices;
  return [
    if (notices != null)
      for (final notice in notices)
        if (view.filter.matches(notice) || view.stickyIds.contains(notice.id))
          notice,
  ];
}

@riverpod
int unreadCount(Ref ref) {
  return ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;
}
