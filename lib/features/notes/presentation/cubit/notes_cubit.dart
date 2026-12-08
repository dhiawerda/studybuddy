import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/domain/usecases/count_notes.dart';
import '../../../subjects/domain/usecases/delete_subject.dart';
import '../../../subjects/domain/usecases/rename_subject.dart';
import '../../../subjects/domain/usecases/watch_subjects.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

/// The "Subject notes" screen: the live notes list, plus the subject's
/// name and its Rename / Delete menu (through the subjects use cases).
class NotesCubit extends Cubit<NotesState> {
  NotesCubit(
    this._watchNotes,
    this._watchSubjects,
    this._renameSubject,
    this._deleteSubject,
    this._countNotes,
  ) : super(const NotesState());

  final WatchNotes _watchNotes;
  final WatchSubjects _watchSubjects;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountNotes _countNotes;

  late String _subjectId;
  StreamSubscription<List<Note>>? _notes;
  StreamSubscription<List<Subject>>? _subjects;

  static String _message(Object error) =>
      error is Failure ? error.message : 'Something went wrong. Try again.';

  /// Starts (or restarts, for "Try again") the live lists.
  Future<void> watch(String subjectId) async {
    _subjectId = subjectId;
    await _notes?.cancel();
    await _subjects?.cancel();
    if (isClosed) return;
    emit(state.copyWith(status: NotesStatus.loading));
    _notes = _watchNotes(subjectId).listen(
      (notes) =>
          emit(state.copyWith(status: NotesStatus.success, notes: notes)),
      onError: (Object error) => emit(
        state.copyWith(
          status: NotesStatus.failure,
          errorMessage: _message(error),
        ),
      ),
    );
    _subjects = _watchSubjects().listen((subjects) {
      final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
      emit(
        subject == null
            ? state.copyWith(subjectGone: true)
            : state.copyWith(subject: subject),
      );
    }, onError: (Object _) {}); // the notes stream already reports errors
  }

  Future<void> renameSubject(String name) async {
    try {
      await _renameSubject(id: _subjectId, name: name);
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(actionMessage: failure.message));
    }
  }

  /// Number of notes for the delete confirmation (AC5), or null (with a
  /// snackbar message) when it can't be read.
  Future<int?> countNotes() async {
    try {
      return await _countNotes(_subjectId);
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(actionMessage: failure.message));
      return null;
    }
  }

  /// Returns true when the delete was started.
  Future<bool> deleteSubject() async {
    try {
      await _deleteSubject(_subjectId);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(actionMessage: failure.message));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _notes?.cancel();
    await _subjects?.cancel();
    return super.close();
  }
}
