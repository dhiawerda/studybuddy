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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final question = state.current;
    final total = state.questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              Row(
                children: [
                  Text(
                    'Question ${state.index + 1} / $total',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (state.index + 1) / total,
                        minHeight: 8,
                        backgroundColor: colors.surfaceContainerHigh,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  border: Border.all(color: colors.outlineVariant),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  question.question,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
                ),
              ),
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
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.45),
                    border: Border.all(
                      color: colors.secondary.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: state.isCorrect ? 'Correct! ' : 'Not quite. ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: question.explanation),
                      ],
                    ),
                    style: theme.textTheme.bodyLarge,
                  ),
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
