/// Field rules from the F1 spec. Each method returns an error message to show
/// under the field, or `null` when the value is valid.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Email with spaces and uppercase removed, as sent to Firebase.
  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String? name(String value) {
    final length = value.trim().length;
    if (length < 2 || length > 40) return 'Name must be 2–40 characters';
    return null;
  }

  static String? email(String value) {
    final email = normalizeEmail(value);
    if (email.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  static String? password(String value) {
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  /// Sign-in only checks that a password was typed.
  static String? loginPassword(String value) {
    if (value.isEmpty) return 'Password is required';
    return null;
  }

  static String? confirmPassword(String password, String confirmation) {
    if (password != confirmation) return "Passwords don't match";
    return null;
  }
}
