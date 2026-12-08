import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

final tNote = Note(
  id: 'note-1',
  subjectId: 'sub-1',
  title: "Dijkstra's shortest path",
  content: 'Greedy algorithm for weighted graphs with no negative edges.',
  updatedAt: DateTime(2026, 12, 8),
);

final tNote2 = Note(
  id: 'note-2',
  subjectId: 'sub-1',
  title: 'Big-O notation',
  content: 'O(1) < O(log n) < O(n) < O(n log n) < O(n²)',
  updatedAt: DateTime(2026, 12, 5),
);
