import 'package:flutter/material.dart';

/// Score ring "x/5" with Retry same quiz / New quiz (AC8).
class QuizResultView extends StatelessWidget {
  const QuizResultView({
    super.key,
    required this.correct,
    required this.total,
    required this.canUseAi,
    required this.onRetry,
    required this.onNewQuiz,
  });

  final int correct;
  final int total;
  final bool canUseAi;
  final VoidCallback onRetry;
  final VoidCallback onNewQuiz;

  String get _headline => switch (correct / total) {
    >= 0.8 => 'Great job!',
    >= 0.5 => 'Nice work!',
    _ => 'Keep practicing!',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: _ScoreRing(correct: correct, total: total),
            ),
            const SizedBox(height: 32),
            Text(
              _headline,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'You answered $correct out of $total questions correctly.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.replay),
              label: const Text('Retry same quiz'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: canUseAi ? onNewQuiz : null,
              icon: Icon(Icons.auto_awesome, color: colors.secondary),
              label: const Text('New quiz'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ring filled to the score, with "x/5" and "Score" inside.
class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.correct, required this.total});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox.square(
      dimension: 168,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: correct / total,
            strokeWidth: 14,
            strokeCap: StrokeCap.round,
            backgroundColor: colors.surfaceContainerHigh,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$correct/$total',
                style: theme.textTheme.headlineLarge?.copyWith(fontSize: 44),
              ),
              Text(
                'Score',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
