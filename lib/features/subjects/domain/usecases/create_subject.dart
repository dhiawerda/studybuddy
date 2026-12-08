import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) async {
    final error =
        SubjectValidators.name(name) ?? SubjectValidators.color(colorValue);
    if (error != null) throw ValidationFailure(error);
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
