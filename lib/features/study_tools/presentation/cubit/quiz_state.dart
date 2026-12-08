import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

enum QuizStatus { idle, loading, inProgress, finished, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.idle,
    this.questions = const [],
    this.index = 0,
    this.selectedIndex,
    this.correctCount = 0,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;

  /// The question shown now (0-based).
  final int index;

  /// The option picked for the current question; null = not answered yet.
  final int? selectedIndex;

  final int correctCount;
  final String? errorMessage;

  QuizQuestion get current => questions[index];
  bool get isAnswered => selectedIndex != null;
  bool get isCorrect => selectedIndex == current.correctIndex;
  bool get isLastQuestion => index == questions.length - 1;

  @override
  List<Object?> get props => [
    status,
    questions,
    index,
    selectedIndex,
    correctCount,
    errorMessage,
  ];
}
