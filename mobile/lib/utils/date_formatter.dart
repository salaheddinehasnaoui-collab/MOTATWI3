class DateFormatter {
  DateFormatter._();

  static String formatDate(
    DateTime? date, {
    String language = 'fr',
  }) {
    if (date == null) return '';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    switch (language) {
      case 'en':
        return '$month/$day/$year';
      case 'ar':
        return '$year/$month/$day';
      default:
        return '$day/$month/$year';
    }
  }

  static String formatTime(DateTime? date) {
    if (date == null) return '';

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  static String formatDateTime(
    DateTime? date, {
    String language = 'fr',
  }) {
    if (date == null) return '';

    final formattedDate = formatDate(
      date,
      language: language,
    );

    final formattedTime = formatTime(date);

    return '$formattedDate $formattedTime';
  }

  static String formatDateRange(
    DateTime? start,
    DateTime? end, {
    String language = 'fr',
  }) {
    if (start == null && end == null) return '';

    if (start != null && end == null) {
      return formatDate(start, language: language);
    }

    if (start == null && end != null) {
      return formatDate(end, language: language);
    }

    return '${formatDate(start, language: language)} - '
        '${formatDate(end, language: language)}';
  }

  static bool isPast(DateTime? date) {
    if (date == null) return false;

    return date.isBefore(DateTime.now());
  }

  static bool isFuture(DateTime? date) {
    if (date == null) return false;

    return date.isAfter(DateTime.now());
  }
}