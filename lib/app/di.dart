import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/network_providers.dart';
import '../core/storage/preferences.dart';
import '../features/notices/data/notice_remote_data_source.dart';
import '../features/notices/data/notice_repository_impl.dart';
import '../features/notices/data/read_state_store.dart';
import '../features/notices/domain/notice_repository.dart';
import '../features/settings/data/settings_repository_impl.dart';
import '../features/settings/domain/settings_repository.dart';
import '../mock_backend/mock_backend_adapter.dart';
import '../mock_backend/mock_backend_controls.dart';
import '../mock_backend/notice_store.dart';

/// Composition root: the one place that binds domain contracts to their data
/// implementations. Features only ever see the contracts.
List<Override> appOverrides({required SharedPreferencesWithCache preferences}) {
  return [
    sharedPreferencesProvider.overrideWithValue(preferences),
    httpClientAdapterProvider.overrideWith((ref) {
      final adapter = MockBackendAdapter(
        loadStore: NoticeStore.load,
        controls: kDebugMode ? ref.watch(mockBackendControlsProvider) : null,
      );
      ref.onDispose(() => adapter.close(force: true));
      return adapter;
    }),
    noticeRepositoryProvider.overrideWith(
      (ref) => NoticeRepositoryImpl(
        NoticeRemoteDataSource(ref.watch(apiClientProvider)),
        ReadStateStore(ref.watch(sharedPreferencesProvider)),
      ),
    ),
    settingsRepositoryProvider.overrideWith(
      (ref) => SettingsRepositoryImpl(ref.watch(sharedPreferencesProvider)),
    ),
  ];
}
