import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

/// One question at a time, feedback after each answer, score at the end
/// (AC6–AC8).
class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  /// Generate quiz / New quiz.
  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// Picks an option. Ignored once the question is answered.
  void answer(int optionIndex) {
    if (state.status != QuizStatus.inProgress || state.isAnswered) return;
    final correct = optionIndex == state.current.correctIndex;
    emit(
      QuizState(
        status: QuizStatus.inProgress,
        questions: state.questions,
        index: state.index,
        selectedIndex: optionIndex,
        correctCount: state.correctCount + (correct ? 1 : 0),
      ),
    );
  }

  /// Next question, or the score after the last one.
  void next() {
    if (state.status != QuizStatus.inProgress || !state.isAnswered) return;
    emit(
      QuizState(
        status: state.isLastQuestion
            ? QuizStatus.finished
            : QuizStatus.inProgress,
        questions: state.questions,
        index: state.isLastQuestion ? state.index : state.index + 1,
        correctCount: state.correctCount,
      ),
    );
  }

  /// Retry same quiz (AC8): same questions, score back to 0.
  void retrySameQuiz() {
    if (state.questions.isEmpty) return;
    emit(QuizState(status: QuizStatus.inProgress, questions: state.questions));
  }
}
