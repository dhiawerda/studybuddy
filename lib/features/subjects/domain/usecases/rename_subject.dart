import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String id, required String name}) async {
    final error = SubjectValidators.name(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.renameSubject(id: id, name: name.trim());
  }
}
