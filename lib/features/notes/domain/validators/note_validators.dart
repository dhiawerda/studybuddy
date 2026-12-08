/// Note rules from spec F2 AC9. Each returns an error message or null.
abstract final class NoteValidators {
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  static String? title(String value) {
    final title = value.trim();
    if (title.isEmpty) return 'Title is required';
    if (title.length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or fewer';
    }
    return null;
  }

  static String? content(String value) => value.length > maxContentLength
      ? 'Content must be 20 000 characters or fewer'
      : null;
}
