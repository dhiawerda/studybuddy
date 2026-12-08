import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

import '../../helpers.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockGenerateFlashcards generateFlashcards;
  final cards = tCards();

  setUp(() => generateFlashcards = MockGenerateFlashcards());

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, success] with 8 cards (AC9)',
    setUp: () =>
        when(() => generateFlashcards(tLongNote))
            .thenAnswer((_) async => cards),
    build: () => FlashcardsCubit(generateFlashcards),
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.success, cards: cards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] on an AiFailure (AC11)',
    setUp: () => when(() => generateFlashcards(any()))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
    build: () => FlashcardsCubit(generateFlashcards),
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'showCard moves the counter and ignores out-of-range values (AC10)',
    build: () => FlashcardsCubit(generateFlashcards),
    seed: () => FlashcardsState(status: FlashcardsStatus.success, cards: cards),
    act: (cubit) => cubit
      ..showCard(2)
      ..showCard(8)
      ..showCard(-1),
    expect: () => [
      FlashcardsState(status: FlashcardsStatus.success, cards: cards, index: 2),
    ],
  );
}
