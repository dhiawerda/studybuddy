import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

void main() {
  group('name', () {
    test('accepts 1 to 40 characters after trimming', () {
      expect(SubjectValidators.name('A'), isNull);
      expect(SubjectValidators.name('  TD  '), isNull);
      expect(SubjectValidators.name('a' * 40), isNull);
    });

    test('rejects an empty or blank name', () {
      expect(SubjectValidators.name(''), 'Name is required');
      expect(SubjectValidators.name('   '), 'Name is required');
    });

    test('rejects more than 40 characters', () {
      expect(
        SubjectValidators.name('a' * 41),
        'Name must be 40 characters or fewer',
      );
    });
  });

  group('color', () {
    test('the palette has exactly 8 colors', () {
      expect(SubjectPalette.colors, hasLength(8));
      expect(SubjectPalette.colors.toSet(), hasLength(8));
    });

    test('accepts a palette color and rejects any other', () {
      expect(SubjectValidators.color(SubjectPalette.colors.first), isNull);
      expect(SubjectValidators.color(0xFF000000), 'Pick a color');
    });
  });
}
