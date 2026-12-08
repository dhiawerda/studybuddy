import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Called when the user swipes or taps previous / next.
  void showCard(int index) {
    if (index < 0 || index >= state.cards.length || index == state.index) {
      return;
    }
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        index: index,
      ),
    );
  }
}
