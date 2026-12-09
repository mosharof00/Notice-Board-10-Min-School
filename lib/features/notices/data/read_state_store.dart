import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores read overrides in one preferences entry. Both boolean values matter
/// because a student can mark a notice unread even if the seed marks it read.
class ReadStateStore {
  ReadStateStore(this._preferences)
    : _overrides = _decode(_preferences.get(_storageKey));

  static const _storageKey = 'notices.read_state';

  final SharedPreferencesWithCache _preferences;
  Map<String, bool> _overrides;

  Map<String, bool> get overrides => _overrides;

  /// Replaces the saved snapshot after the repository has confirmed a save.
  Future<void> replace(Map<String, bool> overrides) async {
    final snapshot = Map<String, bool>.unmodifiable(overrides);
    await _preferences.setString(_storageKey, jsonEncode(snapshot));

    // SharedPreferencesWithCache changes its cache before the platform write.
    // Keep serving the last confirmed snapshot if that write throws.
    _overrides = snapshot;
  }

  static Map<String, bool> _decode(Object? stored) {
    if (stored is! String) return const {};

    final Object? decoded;
    try {
      decoded = jsonDecode(stored);
    } on FormatException {
      return const {};
    }
    if (decoded is! Map<String, Object?>) return const {};

    return Map.unmodifiable({
      for (final MapEntry(:key, :value) in decoded.entries)
        if (value is bool) key: value,
    });
  }
}
