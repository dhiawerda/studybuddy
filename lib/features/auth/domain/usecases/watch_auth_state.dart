import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  /// Emits the signed-in user, or `null` when signed out.
  Stream<AppUser?> call() => _repository.authStateChanges();
}
