import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';

void main() {
  group('title (AC9)', () {
    test('accepts 1 to 80 characters after trimming', () {
      expect(NoteValidators.title('A'), isNull);
      expect(NoteValidators.title('a' * 80), isNull);
      expect(NoteValidators.title('  ${'a' * 80}  '), isNull);
    });

    test('is required', () {
      expect(NoteValidators.title(''), 'Title is required');
      expect(NoteValidators.title('   '), 'Title is required');
    });

    test('rejects more than 80 characters', () {
      expect(
        NoteValidators.title('a' * 81),
        'Title must be 80 characters or fewer',
      );
    });
  });

  group('content (AC9)', () {
    test('accepts empty content and up to 20 000 characters', () {
      expect(NoteValidators.content(''), isNull);
      expect(NoteValidators.content('a' * 20000), isNull);
    });

    test('rejects more than 20 000 characters', () {
      expect(
        NoteValidators.content('a' * 20001),
        'Content must be 20 000 characters or fewer',
      );
    });
  });
}
