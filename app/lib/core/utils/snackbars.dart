import 'package:flutter/material.dart';

import '../error/app_error_code.dart';
import '../localization/app_localizations.dart';

void showMessage(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

void showError(BuildContext context, AppErrorCode code) =>
    showMessage(context, AppLocalizations.of(context).errorMessage(code));
