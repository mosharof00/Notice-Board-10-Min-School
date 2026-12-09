import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
