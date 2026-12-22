import 'package:flutter/material.dart';

/// The app's rounded, outlined form field with a leading icon.
InputDecoration outlinedField(
  BuildContext context, {
  required String label,
  required IconData icon,
  String? hint,
  Color? fillColor,
}) {
  final radius = BorderRadius.circular(12);
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon),
    filled: fillColor != null,
    fillColor: fillColor,
    border: OutlineInputBorder(borderRadius: radius),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
    ),
  );
}
