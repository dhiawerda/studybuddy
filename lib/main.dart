import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/router/auth_refresh_listenable.dart';
import 'features/auth/domain/usecases/watch_auth_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check protects Firebase AI Logic (spec F3 § 6). In debug builds the
  // debug provider prints a token: register it in the Firebase console
  // (README › Firebase AI Logic: App Check).
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );
  await initDependencies();

  // Wait for the restored session so a signed-in user never sees /login
  // (spec F1 AC7).
  final watchAuthState = sl<WatchAuthState>();
  final initialUser = await watchAuthState().first;
  final auth = AuthRefreshListenable(
    watchAuthState().map((user) => user != null),
    initiallySignedIn: initialUser != null,
  );

  runApp(StudyBuddyApp(router: AppRouter.createRouter(auth: auth)));
}
