/// Small text formatters for the notes screens (no extra package needed).
abstract final class NoteFormat {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// "Edited 8 Dec 2026"; "Edited just now" while the server time is pending.
  static String edited(DateTime? date) => date == null
      ? 'Edited just now'
      : 'Edited ${date.day} ${_months[date.month - 1]} ${date.year}';

  /// 20000 → "20 000" (thin groups of 3, as in the Stitch design).
  static String count(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
