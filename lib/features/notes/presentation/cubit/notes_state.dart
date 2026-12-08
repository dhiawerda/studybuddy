import 'package:equatable/equatable.dart';

import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.errorMessage,
    this.subject,
    this.subjectGone = false,
    this.actionMessage,
  });

  final NotesStatus status;
  final List<Note> notes;

  /// Why the notes could not be loaded (shown with a retry button).
  final String? errorMessage;

  /// The subject these notes belong to (app-bar name and color).
  final Subject? subject;

  /// True once the subject no longer exists: the page goes back to the list.
  final bool subjectGone;

  /// A failed rename / delete, shown once in a snackbar.
  final String? actionMessage;

  /// [errorMessage] and [actionMessage] are cleared unless passed again.
  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? errorMessage,
    Subject? subject,
    bool? subjectGone,
    String? actionMessage,
  }) => NotesState(
    status: status ?? this.status,
    notes: notes ?? this.notes,
    errorMessage: errorMessage,
    subject: subject ?? this.subject,
    subjectGone: subjectGone ?? this.subjectGone,
    actionMessage: actionMessage,
  );

  @override
  List<Object?> get props => [
    status,
    notes,
    errorMessage,
    subject,
    subjectGone,
    actionMessage,
  ];
}
