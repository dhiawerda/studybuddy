import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/study_tools/domain/validators/study_tools_validators.dart';

void main() {
  const hint = 'Write at least 200 characters to use AI tools';

  test('the minimum is 200 characters (spec F3 AC2)', () {
    expect(StudyToolsValidators.minNoteLength, 200);
  });

  test('200 characters or more is valid', () {
    expect(StudyToolsValidators.noteContent('a' * 200), isNull);
  });

  test('199 characters gives the AC2 hint', () {
    expect(StudyToolsValidators.noteContent('a' * 199), hint);
  });

  test('surrounding spaces do not count', () {
    expect(StudyToolsValidators.noteContent('  ${'a' * 199}  '), hint);
  });
}
