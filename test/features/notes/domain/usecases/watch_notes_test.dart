import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late WatchNotes watchNotes;

  setUp(() {
    repository = MockNotesRepository();
    watchNotes = WatchNotes(repository);
  });

  test('emits the notes of the subject', () {
    when(() => repository.watchNotes('sub-1'))
        .thenAnswer((_) => Stream.value([tNote, tNote2]));

    expect(watchNotes('sub-1'), emits([tNote, tNote2]));
  });

  test('forwards a Failure from the stream', () {
    when(() => repository.watchNotes(any())).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(watchNotes('sub-1'), emitsError(isA<NetworkFailure>()));
  });
}
