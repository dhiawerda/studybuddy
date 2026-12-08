import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

/// A note long enough for the AI tools (≥ 200 characters).
final tLongNote = Note(
  id: 'note-1',
  subjectId: 'sub-1',
  title: "Dijkstra's shortest path",
  content:
      'Dijkstra finds the shortest path from one source vertex to every '
      'other vertex of a weighted graph whose edge weights are not negative. '
      'It keeps a min-priority queue of tentative distances and relaxes the '
      'outgoing edges of the closest unvisited vertex at each step.',
  updatedAt: DateTime(2026, 12, 8, 10),
);

/// A note too short for the AI tools (< 200 characters, spec F3 AC2).
final tShortNote = Note(
  id: 'note-2',
  subjectId: 'sub-1',
  title: 'BFS',
  content: 'Breadth-first search visits vertices level by level.',
  updatedAt: DateTime(2026, 12, 8, 10),
);

const tBullets = [
  'Finds single-source shortest paths.',
  'Needs non-negative edge weights.',
  'Uses a min-priority queue.',
];

List<QuizQuestion> tQuestions() => [
  for (var i = 0; i < 5; i++)
    QuizQuestion(
      question: 'Question ${i + 1}?',
      options: const ['Alpha', 'Beta', 'Gamma', 'Delta'],
      correctIndex: i % 4,
      explanation: 'Because ${i + 1}.',
    ),
];

List<Flashcard> tCards() => [
  for (var i = 0; i < 8; i++)
    Flashcard(front: 'Term ${i + 1}', back: 'Answer ${i + 1}'),
];

/// The failure the AI use cases throw for a note that is too short (AC2).
final isShortNoteFailure = isA<ValidationFailure>().having(
  (failure) => failure.message,
  'message',
  'Write at least 200 characters to use AI tools',
);
