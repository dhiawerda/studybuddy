import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/presentation/widgets/note_format.dart';

void main() {
  test('edited shows day, short month and year', () {
    expect(NoteFormat.edited(DateTime(2026, 12, 8)), 'Edited 8 Dec 2026');
    expect(NoteFormat.edited(DateTime(2027, 1, 31)), 'Edited 31 Jan 2027');
  });

  test('edited while the server time is pending', () {
    expect(NoteFormat.edited(null), 'Edited just now');
  });

  test('count groups thousands with a space', () {
    expect(NoteFormat.count(0), '0');
    expect(NoteFormat.count(999), '999');
    expect(NoteFormat.count(1240), '1 240');
    expect(NoteFormat.count(20000), '20 000');
  });
}
