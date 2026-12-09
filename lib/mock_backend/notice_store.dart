import 'dart:convert';

import 'package:flutter/services.dart';

typedef _Json = Map<String, Object?>;

/// Session-scoped state for the fake server. The asset is shared across app
/// launches, while each store starts with its own copy of the read flags.
class NoticeStore {
  NoticeStore._(this._notices, this._now);

  static const assetPath = 'assets/mock/notices.json';

  static Future<NoticeStore> load({
    AssetBundle? bundle,
    DateTime Function() now = DateTime.now,
  }) async {
    final source = await (bundle ?? rootBundle).loadString(assetPath);
    final seed = jsonDecode(source) as _Json;
    final anchor = DateTime.parse(seed['server_time'] as String);
    final offset = now().toUtc().difference(anchor);
    final notices = (seed['notices'] as List<Object?>).cast<_Json>();
    notices.sort(
      (first, second) =>
          DateTime.parse(second['published_at'] as String)
              .compareTo(DateTime.parse(first['published_at'] as String)),
    );

    return NoticeStore._({
      for (final notice in notices)
        notice['id'] as String: {
          ...notice,
          'published_at': DateTime.parse(notice['published_at'] as String)
              .toUtc()
              .add(offset)
              .toIso8601String(),
        },
    }, now);
  }

  final Map<String, _Json> _notices;
  final DateTime Function() _now;

  Map<String, Object?> feed({required bool unreadOnly, required bool empty}) {
    final notices = <_Json>[
      // EMPTY STATE DEMO: comment out the loop and its body below.
      for (final notice in _notices.values)
        if (!empty && (!unreadOnly || notice['is_read'] == false))
          Map.of(notice),
    ];

    return {
      'server_time': _now().toUtc().toIso8601String(),
      'notices': notices,
    };
  }

  Map<String, Object?>? setRead(String id, {required bool isRead}) {
    final notice = _notices[id];
    if (notice == null) return null;

    notice['is_read'] = isRead;
    return {'id': id, 'is_read': isRead};
  }

  int markAllRead() {
    var updated = 0;
    for (final notice in _notices.values) {
      if (notice['is_read'] == false) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return updated;
  }
}
