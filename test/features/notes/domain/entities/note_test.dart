import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

void main() {
  Note noteWith({DateTime? summaryUpdatedAt}) => Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'BFS',
    content: 'Level by level.',
    summary: '• Level by level.',
    updatedAt: DateTime(2026, 12, 8),
    summaryUpdatedAt: summaryUpdatedAt,
  );

  test('notes with the same fields are equal', () {
    expect(
      noteWith(summaryUpdatedAt: DateTime(2026, 12, 9)),
      noteWith(summaryUpdatedAt: DateTime(2026, 12, 9)),
    );
  });

  test('notes that differ only in summaryUpdatedAt are not equal', () {
    // The server timestamp arrives in a later snapshot: that change must
    // reach the UI (F3 AC4, AC5).
    expect(
      noteWith(),
      isNot(noteWith(summaryUpdatedAt: DateTime(2026, 12, 9))),
    );
  });
}
