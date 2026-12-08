import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

import '../../helpers.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockSummarizeNote summarizeNote;
  final now = DateTime(2026, 12, 8, 12);
  const saved = '• One\n• Two\n• Three';

  setUp(() => summarizeNote = MockSummarizeNote());

  SummaryCubit build() => SummaryCubit(summarizeNote, now: () => now);

  Note noteWith({DateTime? updatedAt, DateTime? summaryUpdatedAt}) => Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'T',
    content: tLongNote.content,
    summary: saved,
    updatedAt: updatedAt,
    summaryUpdatedAt: summaryUpdatedAt,
  );

  group('generate (AC3)', () {
    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, success] with the summary and its time',
      setUp: () =>
          when(() => summarizeNote(tLongNote)).thenAnswer((_) async => saved),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.success,
          summary: saved,
          generatedAt: now,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, failure] on an AiFailure (AC11)',
      setUp: () => when(() => summarizeNote(any()))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => const [
        SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    test('no emit after close (user left the hub, spec § 7)', () async {
      when(() => summarizeNote(any())).thenAnswer((_) async => saved);
      final cubit = build();
      final states = <SummaryState>[];
      final sub = cubit.stream.listen(states.add);

      final generating = cubit.generate(tLongNote);
      await cubit.close();
      await generating;
      await sub.cancel();

      expect(states, const [SummaryState(status: SummaryStatus.loading)]);
    });
  });

  group('show a saved summary (AC4, AC5)', () {
    blocTest<SummaryCubit, SummaryState>(
      'a note without a summary stays idle',
      build: build,
      act: (cubit) => cubit.show(tLongNote),
      expect: () => const [SummaryState()],
    );

    blocTest<SummaryCubit, SummaryState>(
      'shows the saved summary and its date at once',
      build: build,
      act: (cubit) => cubit.show(
        noteWith(
          updatedAt: DateTime(2026, 12, 1),
          summaryUpdatedAt: DateTime(2026, 12, 2),
        ),
      ),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: saved,
          generatedAt: DateTime(2026, 12, 2),
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'isStale when the note was edited after the summary',
      build: build,
      act: (cubit) => cubit.show(
        noteWith(
          updatedAt: DateTime(2026, 12, 3),
          summaryUpdatedAt: DateTime(2026, 12, 2),
        ),
      ),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: saved,
          generatedAt: DateTime(2026, 12, 2),
          isStale: true,
        ),
      ],
    );
  });

  test('bullets strips the "•" of each line', () {
    expect(const SummaryState(summary: saved).bullets, ['One', 'Two', 'Three']);
  });
}
