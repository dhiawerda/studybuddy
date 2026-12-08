import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(String name) async {
    final error = AuthValidators.name(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.updateDisplayName(name.trim());
  }
}
