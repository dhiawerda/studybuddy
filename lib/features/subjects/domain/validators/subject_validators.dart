import '../entities/subject_palette.dart';

/// Subject rules from spec F2 AC2. Each returns an error message or null.
abstract final class SubjectValidators {
  static const int maxNameLength = 40;

  static String? name(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Name is required';
    if (name.length > maxNameLength) {
      return 'Name must be $maxNameLength characters or fewer';
    }
    return null;
  }

  static String? color(int value) =>
      SubjectPalette.colors.contains(value) ? null : 'Pick a color';
}
