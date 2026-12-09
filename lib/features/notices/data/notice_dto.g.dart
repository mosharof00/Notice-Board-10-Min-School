// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => _NoticeDto(
  id: json['id'] as String,
  category: $enumDecode(
    _$NoticeCategoryEnumMap,
    json['category'],
    unknownValue: NoticeCategory.unknown,
  ),
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: DateTime.parse(json['published_at'] as String),
  isRead: json['is_read'] as bool,
  link: json['link'] == null ? null : Uri.parse(json['link'] as String),
);

const _$NoticeCategoryEnumMap = {
  NoticeCategory.classes: 'classes',
  NoticeCategory.exams: 'exams',
  NoticeCategory.general: 'general',
  NoticeCategory.unknown: 'unknown',
};

_NoticeFeedDto _$NoticeFeedDtoFromJson(Map<String, dynamic> json) =>
    _NoticeFeedDto(
      serverTime: DateTime.parse(json['server_time'] as String),
      notices: (json['notices'] as List<dynamic>)
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
