import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

import '../../helpers.dart';

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockStudyAiRepository ai;
  late GenerateFlashcards generateFlashcards;

  setUp(() {
    ai = MockStudyAiRepository();
    generateFlashcards = GenerateFlashcards(ai);
  });

  test('returns the 8 cards from the repository', () async {
    final cards = tCards();
    when(() => ai.generateFlashcards(tLongNote)).thenAnswer((_) async => cards);

    expect(await generateFlashcards(tLongNote), cards);
  });

  test('rethrows an AiFailure', () {
    when(() => ai.generateFlashcards(any()))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    expect(() => generateFlashcards(tLongNote), throwsA(isA<AiFailure>()));
  });

  test('a note under 200 characters: ValidationFailure, no AI call (AC2)', () {
    expect(() => generateFlashcards(tShortNote), throwsA(isShortNoteFailure));
    verifyNever(() => ai.generateFlashcards(any()));
  });
}
