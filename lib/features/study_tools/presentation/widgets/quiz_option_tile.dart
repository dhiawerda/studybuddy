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
    final style = _OptionStyle.of(look, theme.colorScheme);
    return Semantics(
      button: true,
      label: 'Option $letter',
      child: Material(
        color: style.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: style.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _LetterBadge(letter: letter, style: style),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: style.text,
                    ),
                  ),
                ),
                if (style.icon case final icon?) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: style.border),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The colors and icon of one [QuizOptionLook].
class _OptionStyle {
  const _OptionStyle({
    required this.border,
    required this.fill,
    required this.badge,
    required this.onBadge,
    required this.text,
    this.icon,
  });

  factory _OptionStyle.of(QuizOptionLook look, ColorScheme colors) =>
      switch (look) {
        QuizOptionLook.neutral => _OptionStyle(
          border: colors.outlineVariant,
          fill: colors.surfaceContainerLowest,
          badge: colors.surfaceContainer,
          onBadge: colors.onSurface,
          text: colors.onSurface,
        ),
        QuizOptionLook.correct => _OptionStyle(
          border: colors.secondary,
          fill: colors.secondaryContainer.withValues(alpha: 0.6),
          badge: colors.secondary,
          onBadge: colors.onSecondary,
          text: colors.onSurface,
          icon: Icons.check_circle_outline,
        ),
        QuizOptionLook.wrong => _OptionStyle(
          border: colors.error,
          fill: colors.errorContainer.withValues(alpha: 0.6),
          badge: colors.error,
          onBadge: colors.onError,
          text: colors.error,
          icon: Icons.cancel_outlined,
        ),
      };

  final Color border;
  final Color fill;
  final Color badge;
  final Color onBadge;
  final Color text;
  final IconData? icon;
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter, required this.style});

  final String letter;
  final _OptionStyle style;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: style.badge,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      letter,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: style.onBadge, fontWeight: FontWeight.w600),
    ),
  );
}
