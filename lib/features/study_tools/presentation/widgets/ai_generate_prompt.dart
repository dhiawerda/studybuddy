import 'package:flutter/material.dart';

import '../../../../core/ai/ai_config.dart';

/// The idle state of a tab: nothing is generated until the user taps
/// (AC1). Disabled with a hint when the note is too short (AC2).
class AiGeneratePrompt extends StatelessWidget {
  const AiGeneratePrompt({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.enabled,
    required this.onGenerate,
  });

  static const String shortNoteHint =
      'Write at least ${AiConfig.minNoteLength} characters to use AI tools';

  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final bool enabled;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: colors.secondaryContainer,
              child: Icon(icon, size: 36, color: colors.secondary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: enabled ? onGenerate : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 28),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: Text(buttonLabel),
            ),
            if (!enabled) ...[
              const SizedBox(height: 12),
              Text(
                shortNoteHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
