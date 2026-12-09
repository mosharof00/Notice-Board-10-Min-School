import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { classes, exams, general, unknown }

@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({
    required String english,
    required String bangla,
  }) = _LocalizedText;

  String forLanguage(String languageCode) {
    return languageCode == 'bn' && bangla.trim().isNotEmpty ? bangla : english;
  }
}

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,
    Uri? link,
  }) = _Notice;
}

@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) {
    return switch (this) {
      all => true,
      unread => !notice.isRead,
      exams => notice.category == NoticeCategory.exams,
      classes => notice.category == NoticeCategory.classes,
      general => notice.category == NoticeCategory.general,
    };
  }
}
