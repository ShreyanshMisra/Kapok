import 'package:flutter/widgets.dart';

/// Cutting text for display. Counts whole characters, because Flutter refuses
/// to draw text that holds half an emoji.
extension TextUtils on String {
  /// The first [max] characters followed by [ellipsis], or all of it if it
  /// fits.
  String truncated(int max, {String ellipsis = '...'}) =>
      characters.length > max ? '${characters.take(max)}$ellipsis' : this;

  /// The letter shown in place of a profile picture.
  String get initial =>
      trim().isEmpty ? '?' : trim().characters.first.toUpperCase();
}
