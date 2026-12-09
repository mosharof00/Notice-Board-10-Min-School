import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/network/api_endpoints.dart';
import 'package:notice_board/core/network/network_providers.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('boots into the notices screen in English', (tester) async {
    await pumpApp(tester);
    expect(find.text('Notices'), findsOneWidget);
  });

  testWidgets('settings switch the language to Bangla', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
  });

  testWidgets('settings switch the app to dark mode', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('a developer switch resets after the mock handles a request', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    final toggle = find.widgetWithText(SwitchListTile, 'Fail next load');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    final adapter = ProviderScope.containerOf(tester.element(toggle))
        .read(httpClientAdapterProvider)!;
    ResponseBody? response;
    final request = adapter
        .fetch(RequestOptions(path: ApiEndpoints.notices), null, null)
        .then((body) => response = body);

    await tester.pump(const Duration(milliseconds: 4999));
    expect(response, isNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect((await request).statusCode, 500);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
  });
}
