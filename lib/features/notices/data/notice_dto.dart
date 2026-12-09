import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

@Freezed(toJson: false)
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    @JsonKey(unknownEnumValue: NoticeCategory.unknown)
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    Uri? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, Object?> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() {
    return Notice(
      id: id,
      category: category,
      title: LocalizedText(english: titleEn, bangla: titleBn),
      body: LocalizedText(english: bodyEn, bangla: bodyBn),
      publishedAt: publishedAt,
      isRead: isRead,
      link: link,
    );
  }
}

@Freezed(toJson: false)
abstract class NoticeFeedDto with _$NoticeFeedDto {
  const NoticeFeedDto._();

  const factory NoticeFeedDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticeFeedDto;

  factory NoticeFeedDto.fromJson(Map<String, Object?> json) =>
      _$NoticeFeedDtoFromJson(json);

  NoticeFeed toDomain() {
    return NoticeFeed(
      serverTime: serverTime,
      notices: [for (final notice in notices) notice.toDomain()],
    );
  }
}
