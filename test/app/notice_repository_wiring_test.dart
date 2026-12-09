import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/di.dart';
import 'package:notice_board/core/network/network_providers.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'production wiring restores read and unread flags in a new app session',
    () async {
      ProviderContainer openApp(SharedPreferencesWithCache preferences) {
        return ProviderContainer(
          overrides: [
            ...appOverrides(preferences: preferences),
            connectivityProvider.overrideWithValue(_OnlineConnectivity()),
          ],
        );
      }

      final firstApp = openApp(await createTestPreferences());
      try {
        final repository = firstApp.read(noticeRepositoryProvider);
        final feed = await repository.fetchNotices();
        expect(feed.notices, hasLength(12));
        expect(feed.notices.where(NoticeFilter.unread.matches), hasLength(5));

        await repository.markAsRead('n_001');
        await repository.markAsUnread('n_002');
      } finally {
        firstApp.dispose();
      }

      final restartedApp = openApp(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(),
        ),
      );
      addTearDown(restartedApp.dispose);
      final feed = await restartedApp
          .read(noticeRepositoryProvider)
          .fetchNotices();
      final byId = {
        for (final notice in feed.notices) notice.id: notice.isRead,
      };
      expect(byId, containsPair('n_001', true));
      expect(byId, containsPair('n_002', false));
      expect(feed.notices.where(NoticeFilter.unread.matches), hasLength(5));
    },
  );
}

class _OnlineConnectivity extends Fake implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return [ConnectivityResult.wifi];
  }
}
