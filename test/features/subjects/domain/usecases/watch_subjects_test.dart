import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late WatchSubjects watchSubjects;

  setUp(() {
    repository = MockSubjectsRepository();
    watchSubjects = WatchSubjects(repository);
  });

  test('emits the subjects from the repository', () {
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value([tSubject, tSubject2]));

    expect(watchSubjects(), emits([tSubject, tSubject2]));
  });

  test('forwards a Failure from the stream', () {
    when(() => repository.watchSubjects()).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(watchSubjects(), emitsError(isA<NetworkFailure>()));
  });
}
