import 'package:flutter/material.dart';

enum QuizOptionLook { neutral, correct, wrong }

/// One answer button: letter badge + text; after answering it turns teal
/// (right answer) or red (wrong pick), as in the Stitch design (AC7).
class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.look,
    required this.onTap,
  });

  final String letter;
  final String text;
  final QuizOptionLook look;

  /// Null once the question is answered.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (border, fill, badge, onBadge, textColor, icon) = switch (look) {
      QuizOptionLook.neutral => (
        colors.outlineVariant,
        colors.surfaceContainerLowest,
        colors.surfaceContainer,
        colors.onSurface,
        colors.onSurface,
        null,
      ),
      QuizOptionLook.correct => (
        colors.secondary,
        colors.secondaryContainer.withValues(alpha: 0.6),
        colors.secondary,
        colors.onSecondary,
        colors.onSurface,
        Icons.check_circle_outline,
      ),
      QuizOptionLook.wrong => (
        colors.error,
        colors.errorContainer.withValues(alpha: 0.6),
        colors.error,
        colors.onError,
        colors.error,
        Icons.cancel_outlined,
      ),
    };
    return Semantics(
      button: true,
      label: 'Option $letter',
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badge,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    letter,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: onBadge,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: textColor,
                    ),
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: border),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
