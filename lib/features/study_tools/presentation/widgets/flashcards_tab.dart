import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'ai_error_view.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'flip_card.dart';

/// Flashcards tab (AC9, AC10).
class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note, required this.canUseAi});

  final Note note;
  final bool canUseAi;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FlashcardsCubit>();
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status || previous.cards != current.cards,
      builder: (context, state) => switch (state.status) {
        FlashcardsStatus.idle => AiGeneratePrompt(
          icon: Icons.style_outlined,
          title: 'Flashcards',
          message: 'Memorize the key ideas with 8 cards you can flip.',
          buttonLabel: 'Generate flashcards',
          enabled: canUseAi,
          onGenerate: () => cubit.generate(note),
        ),
        FlashcardsStatus.loading => const AiLoadingView(
          message: 'Making your flashcards…',
        ),
        FlashcardsStatus.failure => AiErrorView(
          message: state.errorMessage ?? "AI couldn't generate this.",
          onRetry: () => cubit.generate(note),
        ),
        FlashcardsStatus.success => _Deck(initialIndex: state.index),
      },
    );
  }
}

class _Deck extends StatefulWidget {
  const _Deck({required this.initialIndex});

  final int initialIndex;

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  late final _pages = PageController(
    initialPage: widget.initialIndex,
    viewportFraction: 0.9,
  );

  static const _duration = Duration(milliseconds: 250);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<FlashcardsCubit, FlashcardsState>(
    builder: (context, state) => Column(
      children: [
        const SizedBox(height: 16),
        Text(
          '${state.index + 1} / ${state.cards.length}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: PageView.builder(
            controller: _pages,
            itemCount: state.cards.length,
            onPageChanged: context.read<FlashcardsCubit>().showCard,
            itemBuilder: (_, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: FlipCard(card: state.cards[index]),
            ),
          ),
        ),
        _DeckControls(
          onPrevious: state.index == 0
              ? null
              : () => _pages.previousPage(
                  duration: _duration,
                  curve: Curves.easeOut,
                ),
          onNext: state.index == state.cards.length - 1
              ? null
              : () =>
                    _pages.nextPage(duration: _duration, curve: Curves.easeOut),
        ),
      ],
    ),
  );
}

/// Previous / next arrows (null = disabled at either end of the deck).
class _DeckControls extends StatelessWidget {
  const _DeckControls({required this.onPrevious, required this.onNext});

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: Row(
        children: [
          IconButton.outlined(
            tooltip: 'Previous card',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              'Swipe or use the arrows',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton.filled(
            tooltip: 'Next card',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
