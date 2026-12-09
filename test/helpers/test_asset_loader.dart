import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Reads the real translation files from disk without async I/O. The default
/// loader goes through the asset bundle, whose real I/O doesn't complete
/// reliably under the widget-test fake clock.
///
/// Returns a plain [Future.value], not a SynchronousFuture: easy_localization
/// combines loaders with `Future.wait`, which finishes early (with nulls) when
/// a future completes synchronously.
class TestAssetLoader extends AssetLoader {
  const TestAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) {
    final file = File('$path/${locale.languageCode}.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return Future.value(json);
  }
}
