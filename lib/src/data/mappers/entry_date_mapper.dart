/// A business day as the database and the backup file write it.
abstract final class EntryDateMapper {
  static final _pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static String toText(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static DateTime toDate(String text) {
    // WHY: DateTime.parse turns "2026-02-31" into 3 March without a word.
    final date = DateTime.parse(text);
    if (!_pattern.hasMatch(text) || toText(date) != text) {
      throw FormatException('Not a calendar day', text);
    }

    return date;
  }
}
