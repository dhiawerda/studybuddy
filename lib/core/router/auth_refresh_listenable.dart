import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tells go_router to re-run its redirect when the user signs in or out.
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(
    Stream<bool> isSignedInStream, {
    required bool initiallySignedIn,
  }) : _isSignedIn = initiallySignedIn {
    _subscription = isSignedInStream.listen((signedIn) {
      if (signedIn == _isSignedIn) return;
      _isSignedIn = signedIn;
      notifyListeners();
    });
  }

  late final StreamSubscription<bool> _subscription;
  bool _isSignedIn;

  bool get isSignedIn => _isSignedIn;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
