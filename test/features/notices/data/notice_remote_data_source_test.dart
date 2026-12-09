import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/network/api_client.dart';
import 'package:notice_board/features/notices/data/notice_dto.dart';
import 'package:notice_board/features/notices/data/notice_remote_data_source.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/mock_backend/mock_backend_adapter.dart';
import 'package:notice_board/mock_backend/notice_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps the snake case feed and handles an unknown category', () {
    final feed = NoticeFeedDto.fromJson({
      'server_time': '2026-12-09T10:00:00+06:00',
      'notices': [
        {
          'id': 'future-category',
          'category': 'announcements',
          'title_en': 'New notice',
          'title_bn': 'নতুন নোটিশ',
          'body_en': 'Please read this notice.',
          'body_bn': 'নোটিশটি পড়ুন।',
          'published_at': '2026-12-09T09:00:00+06:00',
          'is_read': false,
        },
      ],
    }).toDomain();

    expect(feed.serverTime, DateTime.utc(2026, 12, 9, 4));
    final notice = feed.notices.single;
    expect(notice.id, 'future-category');
    expect(notice.category, NoticeCategory.unknown);
    expect(notice.title.forLanguage('bn'), 'নতুন নোটিশ');
    expect(notice.body.forLanguage('en'), 'Please read this notice.');
    expect(notice.publishedAt, DateTime.utc(2026, 12, 9, 3));
    expect(notice.isRead, isFalse);
    expect(notice.link, isNull);
  });

  test('fetches and saves notices through the real Dio mock', () async {
    final client = ApiClient(
      adapter: MockBackendAdapter(
        loadStore: NoticeStore.load,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      ),
    );
    addTearDown(() => client.dio.close(force: true));
    final remote = NoticeRemoteDataSource(client);

    final feed = (await remote.fetch()).toDomain();
    expect(feed.notices, hasLength(12));
    expect(feed.notices.first.category, NoticeCategory.exams);
    expect(feed.notices.first.link?.host, 'example.com');

    var unread = await remote.fetch(unreadOnly: true);
    expect(unread.notices, hasLength(5));
    final id = unread.notices.first.id;
    await remote.setRead(id, isRead: true);
    unread = await remote.fetch(unreadOnly: true);
    expect(unread.notices.map((notice) => notice.id), isNot(contains(id)));

    await remote.setRead(id, isRead: false);
    expect(await remote.markAllRead(), 5);
    expect((await remote.fetch(unreadOnly: true)).notices, isEmpty);
  });
}
