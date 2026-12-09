import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/l10n/app_locales.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final (preferences, _, _, _) = await (
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
    EasyLocalization.ensureInitialized(),
    initializeDateFormatting(),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ).wait;

  runApp(
    ProviderScope(
      overrides: appOverrides(preferences: preferences),
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.fallback,
        path: AppLocales.translationsPath,
        useOnlyLangCode: true,
        child: const NoticeBoardApp(),
      ),
    ),
  );
}
