import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature presentation never imports or exports a data layer', () {
    final directive = RegExp(
      r'^\s*(?:import|export)\s+[^;]+;',
      multiLine: true,
    );
    final uriLiteral = RegExp(r'''['"]([^'"]+)['"]''');
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.dart') &&
              file.uri.pathSegments.contains('presentation'),
        );
    expect(files, isNotEmpty);

    final violations = <String>[];
    for (final file in files) {
      for (final match in directive.allMatches(file.readAsStringSync())) {
        for (final uri in uriLiteral.allMatches(match.group(0)!)) {
          final path = uri.group(1)!;
          if (path.split('/').contains('data')) {
            violations.add('${file.path} imports or exports $path');
          }
        }
      }
    }
    expect(violations, isEmpty);
  });
}
