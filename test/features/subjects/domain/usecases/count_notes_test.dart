import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_notes.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late CountNotes countNotes;

  setUp(() {
    repository = MockSubjectsRepository();
    countNotes = CountNotes(repository);
  });

  test('returns the number of notes in the subject', () async {
    when(() => repository.countNotes(any())).thenAnswer((_) async => 3);

    expect(await countNotes('sub-1'), 3);
    verify(() => repository.countNotes('sub-1')).called(1);
  });

  test('rethrows a repository Failure', () {
    when(() => repository.countNotes(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => countNotes('sub-1'), throwsA(isA<NetworkFailure>()));
  });
}
