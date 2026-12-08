import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late DeleteSubject deleteSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    deleteSubject = DeleteSubject(repository);
  });

  test('deletes the subject through the repository', () async {
    when(() => repository.deleteSubject(any())).thenAnswer((_) async {});

    await deleteSubject('sub-1');

    verify(() => repository.deleteSubject('sub-1')).called(1);
  });

  test('rethrows a repository Failure', () {
    when(() => repository.deleteSubject(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => deleteSubject('sub-1'), throwsA(isA<NetworkFailure>()));
  });
}
