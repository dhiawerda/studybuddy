import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

const tIndigo = 0xFF4A5D8F;
const tTeal = 0xFF276863;

final tSubject = Subject(
  id: 'sub-1',
  name: 'Algorithms',
  colorValue: tIndigo,
  createdAt: DateTime(2026, 12, 1),
);

final tSubject2 = Subject(
  id: 'sub-2',
  name: 'Databases',
  colorValue: tTeal,
  createdAt: DateTime(2026, 12, 2),
);
