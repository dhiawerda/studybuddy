import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const SummaryState());

  final SummarizeNote _summarizeNote;
  final DateTime Function() _now;

  /// Shows the saved summary at once, if there is one (AC4, AC5).
  void show(Note note) {
    final summary = note.summary;
    if (summary == null || summary.trim().isEmpty) {
      emit(const SummaryState());
      return;
    }
    final updatedAt = note.updatedAt;
    final generatedAt = note.summaryUpdatedAt;
    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: summary,
        generatedAt: generatedAt,
        isStale:
            updatedAt != null &&
            generatedAt != null &&
            updatedAt.isAfter(generatedAt),
      ),
    );
  }

  /// Generate or Regenerate (AC3). Only on a tap: never automatic.
  Future<void> generate(Note note) async {
    emit(const SummaryState(status: SummaryStatus.loading));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          generatedAt: _now(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
