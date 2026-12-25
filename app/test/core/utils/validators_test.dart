import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapok_app/core/localization/app_localizations.dart';
import 'package:kapok_app/core/utils/validators.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('email ignores the space autofill adds after it', () {
    expect(Validators.validateEmail('ana@example.org ', l10n: l10n), isNull);
    expect(Validators.validateEmail('ana@example', l10n: l10n), isNotNull);
  });

  test('a name needs more than spaces', () {
    expect(
      Validators.validateName('    ', l10n: l10n),
      l10n.validationNameRequired,
    );
    expect(Validators.validateName(' Al ', l10n: l10n), isNull);
  });
}
