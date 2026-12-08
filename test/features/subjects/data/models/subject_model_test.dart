import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject_palette.dart';

import '../../helpers.dart';

void main() {
  test('fromMap reads a stored subject and converts it to the entity', () {
    final model = SubjectModel.fromMap('sub-1', {
      'name': 'Algorithms',
      'colorValue': tIndigo,
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
    });

    expect(model.toEntity(), tSubject);
  });

  test('a pending server timestamp gives a null createdAt', () {
    final model = SubjectModel.fromMap('sub-1', {
      'name': 'Algorithms',
      'colorValue': tIndigo,
      'createdAt': null,
    });

    expect(model.createdAt, isNull);
  });

  test('missing fields fall back to safe defaults', () {
    final model = SubjectModel.fromMap('sub-1', {});

    expect(model.name, '');
    expect(model.colorValue, SubjectPalette.colors.first);
  });

  test('toMap writes name and colorValue only', () {
    const model = SubjectModel(id: 'x', name: 'Algorithms', colorValue: tTeal);

    expect(model.toMap(), {'name': 'Algorithms', 'colorValue': tTeal});
  });
}
