import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import '../../domain/validators/note_validators.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  late String _subjectId;
  String? _noteId;

  /// [noteId] null = new note.
  Future<void> load({required String subjectId, String? noteId}) async {
    _subjectId = subjectId;
    _noteId = noteId;
    if (noteId == null) {
      emit(const NoteEditorState(status: NoteEditorStatus.ready));
      return;
    }
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.ready, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// True when the fields differ from what is stored (AC11).
  bool hasChanges({required String title, required String content}) {
    if (state.status == NoteEditorStatus.saved ||
        state.status == NoteEditorStatus.deleted) {
      return false;
    }
    final note = state.note;
    if (note == null) return title.isNotEmpty || content.isNotEmpty;
    return title != note.title || content != note.content;
  }

  Future<void> save({required String title, required String content}) async {
    final titleError = NoteValidators.title(title);
    final contentError = NoteValidators.content(content);
    if (titleError != null || contentError != null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          titleError: titleError,
          contentError: contentError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      final noteId = _noteId;
      if (noteId == null) {
        await _createNote(
          subjectId: _subjectId,
          title: title,
          content: content,
        );
      } else {
        await _updateNote(
          subjectId: _subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.saved));
    } on NotFoundFailure catch (failure) {
      // Deleted on another device: the page shows the message and leaves.
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> delete() async {
    final noteId = _noteId;
    if (noteId == null) return;
    emit(state.copyWith(status: NoteEditorStatus.deleting));
    try {
      await _deleteNote(subjectId: _subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
