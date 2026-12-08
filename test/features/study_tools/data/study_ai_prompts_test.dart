import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/study_tools/data/study_ai_prompts.dart';

import '../helpers.dart';

void main() {
  test('only the task, the note title and its content are sent (AC12)', () {
    final prompt = StudyAiPrompts.withNote(
      StudyAiPrompts.quiz,
      tLongNote.title,
      tLongNote.content,
    );

    expect(
      prompt,
      '${StudyAiPrompts.quiz}\n\n'
      'Note title: ${tLongNote.title}\n\n'
      'Note content:\n${tLongNote.content}',
    );
    for (final private in ['uid', 'email', tLongNote.id, tLongNote.subjectId]) {
      expect(prompt, isNot(contains(private)));
    }
  });

  test('every task asks for the note language (spec § 7)', () {
    for (final task in [
      StudyAiPrompts.summary,
      StudyAiPrompts.quiz,
      StudyAiPrompts.flashcards,
    ]) {
      expect(task, contains('same language as the note'));
    }
  });

  test('quiz and flashcard prompts use the counts from AiConfig', () {
    expect(StudyAiPrompts.quiz, contains('exactly 5 multiple-choice'));
    expect(StudyAiPrompts.flashcards, contains('exactly 8 flashcards'));
  });
}
