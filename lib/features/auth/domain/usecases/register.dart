import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String name,
    required String email,
    required String password,
  }) async {
    final error =
        AuthValidators.name(name) ??
        AuthValidators.email(email) ??
        AuthValidators.password(password);
    if (error != null) throw ValidationFailure(error);
    return _repository.register(
      name: name.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
