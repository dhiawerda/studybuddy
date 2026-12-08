import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject renameSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    renameSubject = RenameSubject(repository);
  });

  test('saves the trimmed name', () async {
    when(
      () => repository.renameSubject(
        id: any(named: 'id'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});

    await renameSubject(id: 'sub-1', name: ' Algo 2 ');

    verify(() => repository.renameSubject(id: 'sub-1', name: 'Algo 2'))
        .called(1);
  });

  test('throws ValidationFailure for a 41-character name', () {
    expect(
      () => renameSubject(id: 'sub-1', name: 'a' * 41),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.renameSubject(
        id: any(named: 'id'),
        name: any(named: 'name'),
      ),
    );
  });

  test('rethrows a repository Failure', () {
    when(
      () => repository.renameSubject(
        id: any(named: 'id'),
        name: any(named: 'name'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => renameSubject(id: 'sub-1', name: 'Algo'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
