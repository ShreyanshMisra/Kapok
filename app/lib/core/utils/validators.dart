import '../localization/app_localizations.dart';

/// Checks for form fields. Names and emails are trimmed first, as the forms do
/// before saving.
abstract final class Validators {
  static String? validateEmail(
    String? value, {
    required AppLocalizations l10n,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return l10n.validationEmailRequired;
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(text)) {
      return l10n.validationEmailInvalid;
    }
    return null;
  }

  static String? validatePassword(
    String? value, {
    required AppLocalizations l10n,
  }) {
    if (value == null || value.isEmpty) {
      return l10n.validationPasswordRequired;
    }
    if (value.length < 6) {
      return l10n.validationPasswordTooShort;
    }
    return null;
  }

  static String? validateName(String? value, {required AppLocalizations l10n}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return l10n.validationNameRequired;
    }
    if (text.length < 2) {
      return l10n.validationNameTooShort;
    }
    if (text.length > 50) {
      return l10n.validationNameTooLong;
    }
    return null;
  }
}
