/// Normalizes JSON/Hive maps (often [LinkedMap] on web) to [Map<String, dynamic>].
Map<String, dynamic> toStringKeyMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map(
      (key, val) => MapEntry(key.toString(), _normalizeValue(val)),
    );
  }
  return {};
}

List<Map<String, dynamic>> toMapList(dynamic value) {
  if (value is! List) return [];
  return value
      .where((e) => e is Map)
      .map((e) => toStringKeyMap(e))
      .toList();
}

dynamic _normalizeValue(dynamic value) {
  if (value is Map) return toStringKeyMap(value);
  if (value is List) {
    return value.map(_normalizeValue).toList();
  }
  return value;
}
