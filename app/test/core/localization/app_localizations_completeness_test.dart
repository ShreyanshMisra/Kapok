import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `flutter gen-l10n` silently falls back to English for a missing Spanish
/// entry, so compare the ARB files directly.
void main() {
  Map<String, dynamic> readArb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  Set<String> keysOf(Map<String, dynamic> arb) =>
      arb.keys.where((key) => !key.startsWith('@')).toSet();

  final en = readArb('en');
  final es = readArb('es');

  test('English and Spanish have the same entries', () {
    expect(keysOf(es).difference(keysOf(en)), isEmpty);
    expect(keysOf(en).difference(keysOf(es)), isEmpty);
  });

  test('no entry is empty', () {
    for (final arb in [en, es]) {
      for (final key in keysOf(arb)) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('translations use the same placeholders', () {
    final placeholder = RegExp(r'\{(\w+)[,}]');
    Set<String?> placeholdersIn(Object? text) =>
        placeholder.allMatches(text! as String).map((m) => m[1]).toSet();
    for (final key in keysOf(en)) {
      expect(placeholdersIn(es[key]), placeholdersIn(en[key]), reason: key);
    }
  });
}
