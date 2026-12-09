import '../../../core/errors/app_failure.dart';
import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'notice_remote_data_source.dart';
import 'read_state_store.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote, this._readState);

  final NoticeRemoteDataSource _remote;
  final ReadStateStore _readState;
  Future<void> _saveQueue = Future.value();

  @override
  Future<NoticeFeed> fetchNotices() async {
    try {
      final feed = (await _remote.fetch()).toDomain();
      await _saveQueue;
      final overrides = _readState.overrides;
      return feed.copyWith(
        notices: [
          for (final notice in feed.notices)
            notice.copyWith(isRead: overrides[notice.id] ?? notice.isRead),
        ],
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppFailure.from(error), stackTrace);
    }
  }

  @override
  Future<void> markAsRead(String id) => _setRead(id, isRead: true);

  @override
  Future<void> markAsUnread(String id) => _setRead(id, isRead: false);

  @override
  Future<void> markAllAsRead(Iterable<String> noticeIds) {
    final ids = noticeIds.toSet();
    return _enqueueSave(() async {
      await _remote.markAllRead();
      await _readState.replace({
        for (final id in _readState.overrides.keys) id: true,
        for (final id in ids) id: true,
      });
    });
  }

  Future<void> _setRead(String id, {required bool isRead}) {
    return _enqueueSave(() async {
      await _remote.setRead(id, isRead: isRead);
      await _readState.replace({..._readState.overrides, id: isRead});
    });
  }

  /// Keep remote changes and local snapshots in the same order, including when
  /// a bulk save overlaps a swipe or tap. A failed save leaves the queue usable.
  Future<void> _enqueueSave(Future<void> Function() save) {
    final result = _saveQueue.then((_) async {
      try {
        await save();
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(AppFailure.from(error), stackTrace);
      }
    });
    _saveQueue = result.then((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
