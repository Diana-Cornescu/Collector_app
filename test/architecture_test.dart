import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Import prefixes each layer must not use. Only main.dart connects the layers.
const forbidden = {
  'domain': [
    'package:drift',
    'package:flutter',
    'package:material_ui',
    'package:sqlite3',
    'package:collector/data/',
    'package:collector/ui/',
    'package:collector/main.dart',
  ],
  'ui': [
    'package:drift',
    'package:sqlite3',
    'package:collector/data/',
    'package:collector/main.dart',
  ],
  'data': ['package:collector/ui/', 'package:collector/main.dart'],
};

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Returns the forbidden imports in [source], a file at [path] such as
/// `lib/ui/page.dart`. Relative imports are resolved first.
List<String> badImports(String path, String source) {
  final layer = path.split('/')[1];
  return [
    for (final match in _directive.allMatches(source))
      if (_resolve(path, match[1]!) case final uri
          when forbidden[layer]!.any(uri.startsWith))
        uri,
  ];
}

String _resolve(String path, String uri) {
  if (Uri.parse(uri).hasScheme) return uri;
  final resolved = Uri.parse('package:/$path').resolve(uri).path;
  return resolved.replaceFirst('/lib/', 'package:collector/');
}

void main() {
  test('each layer imports only what it is allowed to', () {
    final files = [
      for (final layer in forbidden.keys)
        ...Directory('lib/$layer')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')),
    ];
    expect(files, isNotEmpty);
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      expect(badImports(path, file.readAsStringSync()), isEmpty, reason: path);
    }
  });

  group('the check itself', () {
    test('catches package and relative imports', () {
      const source = '''
import 'package:collector/data/app_database.dart';
import "../data/app_database.dart";
export 'package:drift/drift.dart';
''';
      expect(badImports('lib/ui/page.dart', source), hasLength(3));
      expect(
        badImports(
          'lib/domain/x.dart',
          "import 'package:flutter/widgets.dart';",
        ),
        hasLength(1),
      );
    });

    test('allows the domain layer everywhere', () {
      const source =
          "import '../domain/database_status.dart';\n"
          "import 'dart:async';";
      expect(badImports('lib/ui/page.dart', source), isEmpty);
      expect(badImports('lib/data/repo.dart', source), isEmpty);
    });
  });
}
