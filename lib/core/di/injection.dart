import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

/// Service locator used by the whole app.
final sl = GetIt.instance;

/// Registers every dependency. Called once from `main()`.
///
/// Repositories and use cases: lazy singletons. Cubits: factories.
Future<void> initDependencies() async {
  // external
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // repositories, use cases and cubits are added feature by feature.
}
