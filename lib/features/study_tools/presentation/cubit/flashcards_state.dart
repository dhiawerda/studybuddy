import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { idle, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.idle,
    this.cards = const [],
    this.index = 0,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;

  /// The card shown now (0-based), for the "3 / 8" counter (AC10).
  final int index;

  final String? errorMessage;

  @override
  List<Object?> get props => [status, cards, index, errorMessage];
}
