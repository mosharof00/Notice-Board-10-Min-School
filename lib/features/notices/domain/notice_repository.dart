import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notice_repository.g.dart';

abstract interface class NoticeRepository {
  Future<NoticeFeed> fetchNotices();

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  /// [noticeIds] is the unread ID snapshot from the full feed, used to
  /// retain the change across restarts after the server confirms the save.
  Future<void> markAllAsRead(Iterable<String> noticeIds);
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('noticeRepositoryProvider is bound in app/di.dart');
}
