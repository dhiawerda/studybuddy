import '../entities/app_user.dart';

/// Authentication and profile contract. Implementations throw a `Failure`.
abstract interface class AuthRepository {
  /// Emits the signed-in user, or `null` when signed out.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user's profile (`users/{uid}`), or `null` when signed out.
  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the account and writes `users/{uid}`.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  /// Saves a new display name and returns the updated user.
  Future<AppUser> updateDisplayName(String name);
}
