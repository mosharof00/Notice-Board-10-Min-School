/// Every path the app calls. The host is fictional: requests are answered by
/// the in-process mock backend, so no real server or API key is involved.
abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.noticeboard.mock';

  static const String notices = '/notices';
  static const String markAllRead = '/notices/read-all';

  static String markRead(String id) => '/notices/$id/read';

  /// Not in the brief's API table: added so swipe-to-unread can persist.
  static String markUnread(String id) => '/notices/$id/unread';
}
