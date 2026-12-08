import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

import '../../../notes/helpers.dart';
import '../../helpers.dart';

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  late SummarizeNote summarizeNote;

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    summarizeNote = SummarizeNote(ai, notes);
  });

  void stubSave() => when(
    () => notes.updateSummary(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
      summary: any(named: 'summary'),
    ),
  ).thenAnswer((_) async {});

  test('returns the bullet list and saves it on the note (AC3)', () async {
    when(() => ai.summarize(tLongNote)).thenAnswer((_) async => tBullets);
    stubSave();

    final summary = await summarizeNote(tLongNote);

    const expected =
        '• Finds single-source shortest paths.\n'
        '• Needs non-negative edge weights.\n'
        '• Uses a min-priority queue.';
    expect(summary, expected);
    verify(
      () => notes.updateSummary(
        subjectId: 'sub-1',
        noteId: 'note-1',
        summary: expected,
      ),
    ).called(1);
  });

  test('AiFailure: rethrows and saves nothing', () {
    when(() => ai.summarize(any()))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    expect(() => summarizeNote(tLongNote), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notes.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });

  test('a note under 200 characters: ValidationFailure, no AI call (AC2)', () {
    expect(() => summarizeNote(tShortNote), throwsA(isShortNoteFailure));
    verifyNever(() => ai.summarize(any()));
  });
}
