import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Firestore shape of `users/{uid}/subjects/{subjectId}/notes/{noteId}`.
/// `createdAt` / `updatedAt` are written by the repository with server
/// timestamps; `summary` is written by F3.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.updatedAt,
    this.summaryUpdatedAt,
  });

  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) => NoteModel(
    id: id,
    subjectId: subjectId,
    title: map['title'] as String? ?? '',
    content: map['content'] as String? ?? '',
    summary: map['summary'] as String?,
    // Null while the server timestamp is still pending.
    updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    summaryUpdatedAt: (map['summaryUpdatedAt'] as Timestamp?)?.toDate(),
  );

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? updatedAt;
  final DateTime? summaryUpdatedAt;

  /// The fields the editor writes (title and content only).
  Map<String, dynamic> toMap() => {'title': title, 'content': content};

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    updatedAt: updatedAt,
    summaryUpdatedAt: summaryUpdatedAt,
  );
}
