/// Converts [source] and every map nested in it to `Map<String, dynamic>`.
///
/// Hive returns `Map<dynamic, dynamic>` for anything read back from disk, so
/// a plain `Map.from` fixes only the outer level and nested casts still throw.
Map<String, dynamic> deepCastMap(Map<dynamic, dynamic> source) => {
  for (final entry in source.entries) '${entry.key}': _deepCast(entry.value),
};

dynamic _deepCast(dynamic value) {
  if (value is Map) return deepCastMap(value);
  if (value is List) return value.map(_deepCast).toList();
  return value;
}
