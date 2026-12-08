import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/count_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import '../../domain/validators/subject_validators.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountNotes _countNotes;

  StreamSubscription<List<Subject>>? _subscription;

  /// Starts (or restarts, for "Try again") the live list.
  Future<void> watch() async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(state.copyWith(status: SubjectsStatus.loading));
    _subscription = _watchSubjects().listen(
      (subjects) => emit(
        state.copyWith(status: SubjectsStatus.success, subjects: subjects),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  /// Called when the create / rename sheet opens.
  void startForm() => emit(state.copyWith(formStatus: SubjectFormStatus.idle));

  Future<void> create({required String name, required int colorValue}) =>
      _submitForm(
        name,
        () => _createSubject(name: name, colorValue: colorValue),
      );

  Future<void> rename({required String id, required String name}) =>
      _submitForm(name, () => _renameSubject(id: id, name: name));

  Future<void> _submitForm(String name, Future<void> Function() save) async {
    final nameError = SubjectValidators.name(name);
    if (nameError != null) {
      emit(
        state.copyWith(
          formStatus: SubjectFormStatus.idle,
          nameError: nameError,
        ),
      );
      return;
    }
    emit(state.copyWith(formStatus: SubjectFormStatus.saving));
    try {
      await save();
      if (isClosed) return;
      emit(state.copyWith(formStatus: SubjectFormStatus.saved));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          formStatus: SubjectFormStatus.idle,
          actionMessage: failure.message,
        ),
      );
    }
  }

  /// Number of notes for "Delete `name` and its N notes?" (AC5), or null
  /// (with a snackbar message) when it can't be read.
  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countNotes(subjectId);
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(actionMessage: failure.message));
      return null;
    }
  }

  /// Returns true when the delete was started.
  Future<bool> delete(String subjectId) async {
    try {
      await _deleteSubject(subjectId);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(actionMessage: failure.message));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
