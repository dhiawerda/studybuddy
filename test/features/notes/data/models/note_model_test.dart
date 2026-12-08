import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';

import '../../helpers.dart';

void main() {
  test('fromMap reads a stored note and converts it to the entity', () {
    final model = NoteModel.fromMap('note-1', 'sub-1', {
      'title': tNote.title,
      'content': tNote.content,
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 8)),
    });

    expect(model.toEntity(), tNote);
  });

  test('reads the F3 summary when present', () {
    final model = NoteModel.fromMap('note-1', 'sub-1', {
      'title': 'T',
      'content': '',
      'summary': 'Short summary',
    });

    expect(model.summary, 'Short summary');
    expect(model.updatedAt, isNull);
  });

  test('toMap writes title and content only', () {
    const model = NoteModel(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'BFS',
      content: 'Queue',
    );

    expect(model.toMap(), {'title': 'BFS', 'content': 'Queue'});
  });

  test('reads summaryUpdatedAt (F3 AC4, AC5)', () {
    final model = NoteModel.fromMap('note-1', 'sub-1', {
      'title': 'T',
      'content': '',
      'summary': '• One',
      'summaryUpdatedAt': Timestamp.fromDate(DateTime(2026, 12, 9)),
    });

    expect(model.toEntity().summaryUpdatedAt, DateTime(2026, 12, 9));
  });
}
