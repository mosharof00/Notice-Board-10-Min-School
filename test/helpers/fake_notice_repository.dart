import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';

final sampleFeed = NoticeFeed(
  serverTime: DateTime(2026, 12, 9, 12),
  notices: [
    Notice(
      id: 'exam',
      category: NoticeCategory.exams,
      title: const LocalizedText(
        english: 'Exam routine published',
        bangla: 'পরীক্ষার সময়সূচি প্রকাশিত হয়েছে',
      ),
      body: const LocalizedText(
        english: 'Check the date and time for each subject.',
        bangla: 'বিষয়ভিত্তিক তারিখ ও সময় দেখে নাও।',
      ),
      publishedAt: DateTime(2026, 12, 9, 10),
      isRead: false,
      link: Uri.parse('https://example.com/files/exam-routine.pdf'),
    ),
    Notice(
      id: 'class',
      category: NoticeCategory.classes,
      title: const LocalizedText(
        english: 'New live class added',
        bangla: 'নতুন লাইভ ক্লাস যোগ হয়েছে',
      ),
      body: const LocalizedText(
        english: 'Bring your questions to the next class.',
        bangla: 'পরের ক্লাসে তোমার প্রশ্নগুলো নিয়ে এসো।',
      ),
      publishedAt: DateTime(2026, 12, 8, 15),
      isRead: false,
    ),
    Notice(
      id: 'holiday',
      category: NoticeCategory.general,
      title: const LocalizedText(
        english: 'Holiday notice',
        bangla: 'ছুটির বিজ্ঞপ্তি',
      ),
      body: const LocalizedText(
        english: 'Classes will resume on Tuesday.',
        bangla: 'মঙ্গলবার থেকে আবার ক্লাস শুরু হবে।',
      ),
      publishedAt: DateTime(2026, 12, 7, 15),
      isRead: true,
    ),
  ],
);

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.feed);

  NoticeFeed feed;
  Future<NoticeFeed> Function()? onFetch;
  Future<void> Function(String)? onRead;
  Future<void> Function(Set<String>)? onMarkAll;
  Future<void> Function(String)? onUnread;

  int fetches = 0;
  final readCalls = <String>[];
  final markAllCalls = <Set<String>>[];
  final unreadCalls = <String>[];

  @override
  Future<NoticeFeed> fetchNotices() async {
    fetches++;
    return onFetch?.call() ?? feed;
  }

  @override
  Future<void> markAsRead(String id) async {
    readCalls.add(id);
    await onRead?.call(id);
    _setRead({id}, isRead: true);
  }

  @override
  Future<void> markAllAsRead(Iterable<String> noticeIds) async {
    final ids = noticeIds.toSet();
    markAllCalls.add(ids);
    await onMarkAll?.call(ids);
    _setRead(feed.notices.map((notice) => notice.id).toSet(), isRead: true);
  }

  @override
  Future<void> markAsUnread(String id) async {
    unreadCalls.add(id);
    await onUnread?.call(id);
    _setRead({id}, isRead: false);
  }

  void _setRead(Set<String> ids, {required bool isRead}) {
    feed = feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          if (ids.contains(notice.id))
            notice.copyWith(isRead: isRead)
          else
            notice,
      ],
    );
  }
}
