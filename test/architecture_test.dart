import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The rules of the folder structure, see the README.
void main() {
  final sources = {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        file.path: file.readAsStringSync(),
  };

  Iterable<String> filesWith(Pattern text, {bool Function(String)? where}) =>
      sources.entries
          .where((file) => where?.call(file.key) ?? true)
          .where((file) => file.value.contains(text))
          .map((file) => file.key);

  test('only data/ folders import Supabase', () {
    expect(
      filesWith('package:supabase', where: (path) => !path.contains('/data/')),
      isEmpty,
    );
  });

  test('only supabase_provider.dart uses the global client', () {
    expect(filesWith('Supabase.instance'), ['lib/data/supabase_provider.dart']);
  });

  test('domain/ does not depend on other layers', () {
    expect(
      filesWith(
        RegExp('/(data|presentation)/|material_ui|flutter_riverpod'),
        where: (path) => path.contains('/domain/'),
      ),
      isEmpty,
    );
  });

  test('data/ does not depend on presentation/', () {
    expect(
      filesWith('/presentation/', where: (path) => path.contains('/data/')),
      isEmpty,
    );
  });

  test('core/ depends on features only in the router and the shell', () {
    expect(
      filesWith(
        'package:downloadak3alaya/features/',
        where: (path) =>
            path.startsWith('lib/core/') &&
            !path.startsWith('lib/core/router/') &&
            !path.startsWith('lib/core/shell/'),
      ),
      isEmpty,
    );
  });

  test('the old Riverpod providers are gone', () {
    expect(filesWith('flutter_riverpod/legacy.dart'), isEmpty);
  });

  test('the price is calculated in one place', () {
    expect(filesWith(RegExp(r'(piastresPerGb|discountRate)\s*[*/]')), [
      'lib/features/cart/domain/pricing_settings.dart',
    ]);
  });

  test('every icon button says what it does', () {
    final unnamed = <String>[];
    for (final MapEntry(key: path, value: code) in sources.entries) {
      for (final match in RegExp(r'\bIconButton\(').allMatches(code)) {
        var end = match.end;
        for (var depth = 1; depth > 0; end++) {
          if (code[end] == '(') depth++;
          if (code[end] == ')') depth--;
        }
        if (!code.substring(match.end, end).contains('tooltip:')) {
          unnamed.add('$path:${code.substring(0, end).split('\n').length}');
        }
      }
    }
    expect(unnamed, isEmpty);
  });

  test('fonts come from the theme', () {
    expect(filesWith('fontFamily:'), isEmpty);
  });

  test('both languages have the same keys, and every key is used', () {
    Set<String> keys(String language) {
      final json = jsonDecode(
        File('assets/translations/$language.json').readAsStringSync(),
      );
      Iterable<String> flatten(Map<String, dynamic> map, String prefix) =>
          map.entries.expand(
            (entry) => entry.value is Map<String, dynamic>
                ? flatten(
                    entry.value as Map<String, dynamic>,
                    '$prefix${entry.key}.',
                  )
                : ['$prefix${entry.key}'],
          );
      return flatten(json as Map<String, dynamic>, '').toSet();
    }

    final english = keys('en');
    expect(keys('ar'), english);

    final code = sources.values.join();
    expect(english.where((key) => !code.contains("'$key'")), isEmpty);

    final used = RegExp(r"'([a-zA-Z_]+(?:\.[a-zA-Z0-9_]+)*)'\s*\.tr\(")
        .allMatches(code)
        .map((match) => match[1]!)
        .toSet();
    expect(used.difference(english), isEmpty);
  });
}
