import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
    this.summaryUpdatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;

  /// Set by F3.1 (AI summary).
  final String? summary;

  /// Null for a moment after saving, until Firestore sets the server time.
  final DateTime? updatedAt;

  /// When [summary] was generated (F3). Null when there is no summary, or for
  /// a moment after saving, until Firestore sets the server time.
  final DateTime? summaryUpdatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    updatedAt,
    summaryUpdatedAt,
  ];
}
