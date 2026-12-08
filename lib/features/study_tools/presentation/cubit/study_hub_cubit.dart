import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

/// Loads the note for the study hub (approved deviation, spec § 6 note).
class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this._getNote) : super(const StudyHubState());

  final GetNote _getNote;

  Future<void> load({required String subjectId, required String noteId}) async {
    emit(const StudyHubState());
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(StudyHubState(status: StudyHubStatus.ready, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
