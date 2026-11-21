class DateHelper {
  /// Returns date string in YYYY-MM-DD format from a DateTime.
  static String toDateString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Parses a date string in YYYY-MM-DD format to DateTime.
  static DateTime fromDateString(String dateString) {
    final parts = dateString.split('-');

    if (parts.length != 3) {
      throw const FormatException(
        'Invalid date format, expected YYYY-MM-DD',
      );
    }

    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
