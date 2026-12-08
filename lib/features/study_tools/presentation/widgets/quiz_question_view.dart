import 'package:flutter/material.dart';

import '../cubit/quiz_state.dart';
import 'quiz_option_tile.dart';

/// One question at a time with progress, 4 options and feedback (AC7).
class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({
    super.key,
    required this.state,
    required this.onAnswer,
    required this.onNext,
  });

  final QuizState state;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  static const _letters = ['A', 'B', 'C', 'D'];

  QuizOptionLook _look(int option) {
    if (!state.isAnswered) return QuizOptionLook.neutral;
    if (option == state.current.correctIndex) return QuizOptionLook.correct;
    if (option == state.selectedIndex) return QuizOptionLook.wrong;
    return QuizOptionLook.neutral;
  }

  @override
  Widget build(BuildContext context) {
    final question = state.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              _QuizProgress(
                number: state.index + 1,
                total: state.questions.length,
              ),
              const SizedBox(height: 16),
              _QuestionCard(question.question),
              const SizedBox(height: 16),
              for (final (index, option) in question.options.indexed) ...[
                QuizOptionTile(
                  letter: _letters[index],
                  text: option,
                  look: _look(index),
                  onTap: state.isAnswered ? null : () => onAnswer(index),
                ),
                const SizedBox(height: 12),
              ],
              if (state.isAnswered)
                _AnswerFeedback(
                  correct: state.isCorrect,
                  explanation: question.explanation,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: state.isAnswered ? onNext : null,
            child: Text(
              state.isLastQuestion ? 'See my score' : 'Next question',
            ),
          ),
        ),
      ],
    );
  }
}

/// "Question 2 / 5" with a progress bar.
class _QuizProgress extends StatelessWidget {
  const _QuizProgress({required this.number, required this.total});

  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Text(
          'Question $number / $total',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: number / total,
              minHeight: 8,
              backgroundColor: colors.surfaceContainerHigh,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
      ),
    );
  }
}

/// "Correct!" / "Not quite." and the one-sentence explanation (AC7).
class _AnswerFeedback extends StatelessWidget {
  const _AnswerFeedback({required this.correct, required this.explanation});

  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.45),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: correct ? 'Correct! ' : 'Not quite. ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: explanation),
          ],
        ),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
