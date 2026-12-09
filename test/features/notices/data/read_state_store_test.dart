import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

void main() {
  const storageKey = 'notices.read_state';

  Future<SharedPreferencesWithCache> openPreferences() {
    return SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
  }

  late _TestPreferencesPlatform platform;

  setUp(() {
    platform = _TestPreferencesPlatform();
    SharedPreferencesAsyncPlatform.instance = platform;
  });

  test(
    'both read and unread overrides survive a new preferences cache',
    () async {
      final store = ReadStateStore(await openPreferences());
      expect(store.overrides, isEmpty);

      await store.replace({'n_001': true, 'n_002': false});

      final reopened = ReadStateStore(await openPreferences());
      expect(reopened.overrides, {'n_001': true, 'n_002': false});
    },
  );

  test('keeps valid saved entries and tolerates corrupt data', () async {
    final preferences = await openPreferences();
    await preferences.setString(
      storageKey,
      '{"n_001":true,"n_002":"false","n_003":false}',
    );
    expect(ReadStateStore(preferences).overrides, {
      'n_001': true,
      'n_003': false,
    });

    await preferences.setString(storageKey, '{invalid');
    expect(ReadStateStore(preferences).overrides, isEmpty);

    await preferences.setBool(storageKey, true);
    expect(ReadStateStore(preferences).overrides, isEmpty);
  });

  test('a failed write leaves the last confirmed snapshot in place', () async {
    final store = ReadStateStore(await openPreferences());
    await store.replace({'n_001': true});

    platform.failWrites = true;
    await expectLater(
      store.replace({'n_001': false}),
      throwsA(isA<StateError>()),
    );
    expect(store.overrides, {'n_001': true});
    expect(ReadStateStore(await openPreferences()).overrides, {'n_001': true});

    platform.failWrites = false;
    await store.replace({'n_001': false});
    expect(ReadStateStore(await openPreferences()).overrides, {'n_001': false});
  });
}

final class _TestPreferencesPlatform extends InMemorySharedPreferencesAsync {
  _TestPreferencesPlatform() : super.empty();

  bool failWrites = false;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (failWrites) throw StateError('Storage unavailable');
    return super.setString(key, value, options);
  }
}
