import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// Set by F3.1 (AI summary).
  final String? summary;

  /// Null for a moment after saving, until Firestore sets the server time.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    updatedAt,
  ];
}
