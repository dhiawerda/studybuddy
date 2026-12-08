import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject createSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    createSubject = CreateSubject(repository);
  });

  void stubCreate() => when(
    () => repository.createSubject(
      name: any(named: 'name'),
      colorValue: any(named: 'colorValue'),
    ),
  ).thenAnswer((_) async {});

  test('saves the trimmed name and the color', () async {
    stubCreate();

    await createSubject(name: '  Algorithms ', colorValue: tIndigo);

    verify(
      () => repository.createSubject(name: 'Algorithms', colorValue: tIndigo),
    ).called(1);
  });

  test('allows a duplicate name (spec § 7)', () async {
    stubCreate();

    await createSubject(name: 'TD', colorValue: tIndigo);
    await createSubject(name: 'TD', colorValue: tTeal);

    verify(
      () => repository.createSubject(
        name: 'TD',
        colorValue: any(named: 'colorValue'),
      ),
    ).called(2);
  });

  test('throws ValidationFailure for a blank name, no repository call', () {
    expect(
      () => createSubject(name: '  ', colorValue: tIndigo),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });

  test('throws ValidationFailure for a color outside the palette', () {
    expect(
      () => createSubject(name: 'Algorithms', colorValue: 0xFF000000),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('rethrows a repository Failure', () {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => createSubject(name: 'Algorithms', colorValue: tIndigo),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
