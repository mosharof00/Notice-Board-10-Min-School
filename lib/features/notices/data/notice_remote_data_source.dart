import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import 'notice_dto.dart';

class NoticeRemoteDataSource {
  const NoticeRemoteDataSource(this._client);

  final ApiClient _client;

  Future<NoticeFeedDto> fetch({bool unreadOnly = false}) {
    return _client.handleRequest(
      () => _client.dio.get<Object?>(
        ApiEndpoints.notices,
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      ),
      (data) => NoticeFeedDto.fromJson(data as Map<String, Object?>),
      'Fetch notices',
    );
  }

  Future<void> setRead(String id, {required bool isRead}) {
    final path = isRead
        ? ApiEndpoints.markRead(id)
        : ApiEndpoints.markUnread(id);
    return _client.handleRequest<void>(() => _client.dio.post<Object?>(path), (
      data,
    ) {
      if (data case {'id': final String savedId, 'is_read': final bool saved}
          when savedId == id && saved == isRead) {
        return;
      }
      throw const FormatException('Unexpected notice save response');
    }, isRead ? 'Mark notice read' : 'Mark notice unread');
  }

  Future<int> markAllRead() {
    return _client.handleRequest(
      () => _client.dio.post<Object?>(ApiEndpoints.markAllRead),
      (data) {
        if (data case {'updated': final int updated} when updated >= 0) {
          return updated;
        }
        throw const FormatException('Unexpected mark-all-read response');
      },
      'Mark all notices read',
    );
  }
}
