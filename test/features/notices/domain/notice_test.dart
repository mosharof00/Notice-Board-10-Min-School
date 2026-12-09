import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/notice.dart';

void main() {
  test('selects Bangla and falls back to English when needed', () {
    const title = LocalizedText(english: 'Exam reminder', bangla: 'পরীক্ষা');
    expect(title.forLanguage('bn'), 'পরীক্ষা');
    expect(title.forLanguage('en'), 'Exam reminder');
    expect(title.forLanguage('fr'), 'Exam reminder');
    expect(title.copyWith(bangla: ' ').forLanguage('bn'), 'Exam reminder');
  });

  test('filters on read status and category', () {
    const text = LocalizedText(english: 'Exam reminder', bangla: 'পরীক্ষা');
    final notice = Notice(
      id: 'notice',
      category: NoticeCategory.exams,
      title: text,
      body: text,
      publishedAt: DateTime.utc(2026, 12, 9),
      isRead: false,
    );

    expect(NoticeFilter.all.matches(notice), isTrue);
    expect(NoticeFilter.unread.matches(notice), isTrue);
    expect(NoticeFilter.unread.matches(notice.copyWith(isRead: true)), isFalse);
    expect(NoticeFilter.exams.matches(notice), isTrue);
    expect(NoticeFilter.classes.matches(notice), isFalse);
    expect(NoticeFilter.general.matches(notice), isFalse);
    expect(
      NoticeFilter.all.matches(
        notice.copyWith(category: NoticeCategory.unknown),
      ),
      isTrue,
    );
  });
}
