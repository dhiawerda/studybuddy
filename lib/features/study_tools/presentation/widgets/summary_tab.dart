import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/app_format.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'ai_error_view.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'stale_summary_banner.dart';

/// Summary tab (AC3–AC5).
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note, required this.canUseAi});

  final Note note;
  final bool canUseAi;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SummaryCubit>();
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) => switch (state.status) {
        SummaryStatus.idle => AiGeneratePrompt(
          icon: Icons.notes,
          title: 'Summary',
          message: 'Get the key points of this note in a few bullets.',
          buttonLabel: 'Generate summary',
          enabled: canUseAi,
          onGenerate: () => cubit.generate(note),
        ),
        SummaryStatus.loading => const AiLoadingView(
          message: 'Writing your summary…',
        ),
        SummaryStatus.failure => AiErrorView(
          message: state.errorMessage ?? "AI couldn't generate this.",
          onRetry: () => cubit.generate(note),
        ),
        SummaryStatus.success => _SummaryResult(
          state: state,
          canUseAi: canUseAi,
          onRegenerate: () => cubit.generate(note),
        ),
      },
    );
  }
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({
    required this.state,
    required this.canUseAi,
    required this.onRegenerate,
  });

  final SummaryState state;
  final bool canUseAi;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: [
            if (state.isStale) ...[
              const StaleSummaryBanner(),
              const SizedBox(height: 16),
            ],
            _SummaryCard(bullets: state.bullets, date: state.generatedAt),
          ],
        ),
      ),
      _RegenerateBar(canUseAi: canUseAi, onRegenerate: onRegenerate),
    ],
  );
}

/// The bullet points with the "Generated `date`" line (AC3, AC4).
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.bullets, required this.date});

  final List<String> bullets;

  /// Null while the server time is pending.
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = this.date;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: colors.secondary),
              const SizedBox(width: 10),
              Text('Summary', style: theme.textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 16),
          for (final bullet in bullets) _BulletRow(bullet),
          const Divider(height: 24),
          Text(
            date == null
                ? 'Generated just now'
                : 'Generated ${AppFormat.shortDate(date)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(top: 9, right: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// Regenerate button, disabled with the AC2 hint for a short note.
class _RegenerateBar extends StatelessWidget {
  const _RegenerateBar({required this.canUseAi, required this.onRegenerate});

  final bool canUseAi;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: canUseAi ? onRegenerate : null,
            icon: const Icon(Icons.refresh),
            label: const Text('Regenerate'),
          ),
          if (!canUseAi) ...[
            const SizedBox(height: 8),
            Text(
              AiGeneratePrompt.shortNoteHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
