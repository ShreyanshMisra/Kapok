import 'dart:math';

final _random = Random.secure();
const _chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

/// A document ID such as `task_1767225600000_k3v9q2xw`.
///
/// Created on the device so offline items have their final ID. The random part
/// keeps two devices that create something in the same millisecond apart.
String newDocumentId(String prefix) {
  final suffix = List.generate(
    8,
    (_) => _chars[_random.nextInt(_chars.length)],
  ).join();
  return '${prefix}_${DateTime.now().millisecondsSinceEpoch}_$suffix';
}
