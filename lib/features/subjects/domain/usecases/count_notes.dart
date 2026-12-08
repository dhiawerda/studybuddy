import '../repositories/subjects_repository.dart';

class CountNotes {
  const CountNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) => _repository.countNotes(subjectId);
}
