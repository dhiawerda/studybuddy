import 'package:equatable/equatable.dart';

/// Front: a question or term. Back: the answer, 30 words or fewer (AC9).
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
