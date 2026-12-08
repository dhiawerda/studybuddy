import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';
import '../../domain/entities/subject_palette.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}`.
/// `createdAt` is written by the repository with a server timestamp.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) =>
      SubjectModel(
        id: id,
        name: map['name'] as String? ?? '',
        colorValue: map['colorValue'] as int? ?? SubjectPalette.colors.first,
        // Null while the server timestamp is still pending.
        createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      );

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {'name': name, 'colorValue': colorValue};

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
