class DateTimeParser {
  /// Parses backend dates that may be ISO-8601 or RFC-1123 like:
  /// - 2025-10-23T11:02:42.000Z
  /// - Thu, 23 Oct 2025 11:02:42 GMT
  ///
  /// Always returns a valid DateTime (falls back to `DateTime.now()`).
  static DateTime parse(dynamic value, {DateTime? fallback}) {
    final fb = fallback ?? DateTime.now();
    if (value == null) return fb;
    if (value is DateTime) return value;

    // Support epoch milliseconds (or seconds if it's too small).
    if (value is int) {
      // Heuristic: if < 10^12 treat as seconds
      return value < 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true).toLocal()
          : DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();
    }
    if (value is double) {
      final v = value.toInt();
      return parse(v, fallback: fb);
    }

    // Support Mongo-like {"$date": 169...}
    if (value is Map) {
      // IMPORTANT: use raw-string keys to avoid `$...` interpolation
      final dateVal = value[r'$date'];
      if (dateVal != null) return parse(dateVal, fallback: fb);
      return fb;
    }

    var s = value.toString();
    s = s.replaceAll('\n', ' ').replaceAll('\r', ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return fb;

    // Fix strings like "Thu, 23 Oct2025 11:02:42 GMT"
    s = s.replaceAllMapped(RegExp(r'([A-Za-z]{3})(\d{4})'), (m) => '${m[1]} ${m[2]}');

    // 1) Try ISO-8601
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    // 2) Try RFC-1123 (HTTP-date) variant: "Thu, 23 Oct 2025 11:02:42 GMT"
    final rfc = _tryParseRfc1123Utc(s);
    if (rfc != null) return rfc.toLocal();

    return fb;
  }

  static DateTime? _tryParseRfc1123Utc(String s) {
    final re = RegExp(
      r'^(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun),?\s+(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})\s+(?:GMT|UTC)$',
    );
    final m = re.firstMatch(s);
    if (m == null) return null;

    final day = int.parse(m.group(1)!);
    final monStr = m.group(2)!.toLowerCase();
    final year = int.parse(m.group(3)!);
    final hour = int.parse(m.group(4)!);
    final minute = int.parse(m.group(5)!);
    final second = int.parse(m.group(6)!);

    const months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final month = months[monStr];
    if (month == null) return null;

    return DateTime.utc(year, month, day, hour, minute, second);
  }
}

