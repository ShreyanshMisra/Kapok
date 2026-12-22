import '../localization/app_localizations.dart';

/// Checks for form fields. Without [AppLocalizations] the messages are in
/// English.
abstract final class Validators {
  static String? validateEmail(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.isEmpty) {
      return l10n?.validationEmailRequired ?? 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return l10n?.validationEmailInvalid ??
          'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.isEmpty) {
      return l10n?.validationPasswordRequired ?? 'Password is required';
    }
    if (value.length < 6) {
      return l10n?.validationPasswordTooShort ??
          'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateName(String? value, {AppLocalizations? l10n}) {
    if (value == null || value.isEmpty) {
      return l10n?.validationNameRequired ?? 'Name is required';
    }
    if (value.length < 2) {
      return l10n?.validationNameTooShort ??
          'Name must be at least 2 characters';
    }
    if (value.length > 50) {
      return l10n?.validationNameTooLong ??
          'Name must be less than 50 characters';
    }
    return null;
  }

  // ─────────────────────────── Team code ───────────────────────
}
