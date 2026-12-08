import '../../../../core/format/app_format.dart';

/// Text formatters for the notes screens.
abstract final class NoteFormat {
  /// "Edited 8 Dec 2026"; "Edited just now" while the server time is pending.
  static String edited(DateTime? date) =>
      date == null ? 'Edited just now' : 'Edited ${AppFormat.shortDate(date)}';
}
