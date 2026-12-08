import 'package:equatable/equatable.dart';

/// One multiple-choice question: 4 options, exactly one correct (F3 AC6).
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;

  /// Index of the correct option in [options] (0–3).
  final int correctIndex;

  /// One sentence shown after answering (AC7).
  final String explanation;

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
