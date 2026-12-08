import 'package:flutter/foundation.dart';

/// A message waiting to be shown on the Login screen.
///
/// Used when a screen closes before it can show its own error: e.g. sign-up
/// creates the account (the router leaves /register), then the profile write
/// fails and the user is signed out (spec F1 § 7).
class AuthNotice extends ValueNotifier<String?> {
  AuthNotice() : super(null);

  void post(String message) => value = message;

  /// Returns the waiting message, if any, and clears it.
  String? consume() {
    final message = value;
    value = null;
    return message;
  }
}
