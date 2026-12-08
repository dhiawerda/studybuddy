import 'package:firebase_core/firebase_core.dart';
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
