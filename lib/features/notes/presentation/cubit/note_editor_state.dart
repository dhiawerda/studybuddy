import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus {
  initial,
  loading,
  ready,
  loadFailure,
  notFound,
  saving,
  saved,
  deleting,
  deleted,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.titleError,
    this.contentError,
    this.errorMessage,
  });

  final NoteEditorStatus status;

  /// The stored note when editing; null for a new note.
  final Note? note;

  final String? titleError;
  final String? contentError;

  /// Load error, or a failed save / delete shown in a snackbar.
  final String? errorMessage;

  bool get isEditing => note != null;

  /// [titleError], [contentError] and [errorMessage] are cleared unless
  /// passed again.
  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    String? titleError,
    String? contentError,
    String? errorMessage,
  }) => NoteEditorState(
    status: status ?? this.status,
    note: note ?? this.note,
    titleError: titleError,
    contentError: contentError,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    note,
    titleError,
    contentError,
    errorMessage,
  ];
}
